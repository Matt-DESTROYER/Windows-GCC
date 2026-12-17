#!/usr/bin/env python3

from __future__ import annotations

import argparse
import hashlib
import http.client
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import tomllib
import urllib.request

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT / "work" / "sources"


class FetchError(Exception):
    pass


DOWNLOAD_ATTEMPTS = 5
DOWNLOAD_TIMEOUT = 120


def download(name: str, url: str, output) -> None:
    for attempt in range(1, DOWNLOAD_ATTEMPTS + 1):
        try:
            output.seek(0)
            output.truncate()
            with urllib.request.urlopen(url, timeout=DOWNLOAD_TIMEOUT) as response:
                shutil.copyfileobj(response, output)
            return
        except urllib.error.HTTPError as error:
            if 400 <= error.code < 500:
                raise FetchError(
                    f"{name}: download failed: HTTP {error.code}"
                ) from error
            failure = error
        except (OSError, http.client.HTTPException) as error:
            failure = error

        if attempt == DOWNLOAD_ATTEMPTS:
            raise FetchError(
                f"{name}: download failed after {attempt} attempts: {failure}"
            ) from failure

        delay = 2 ** attempt
        print(
            f"[retry] {name}: attempt {attempt} failed ({failure}); "
            f"retrying in {delay}s",
            flush=True,
        )
        time.sleep(delay)


def run_git(*args: str, cwd: Path | None = None) -> str:
    result = subprocess.run(
        ["git", *args],
        cwd=cwd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    if result.returncode != 0:
        raise FetchError(
            f"Git command failed: git {' '.join(args)}\n"
            f"{result.stderr.strip()}"
        )

    return result.stdout.strip()


def load_manifest(path: Path) -> list[dict]:
    try:
        with path.open("rb") as file:
            manifest = tomllib.load(file)
    except (OSError, tomllib.TOMLDecodeError) as error:
        raise FetchError(f"Could not read manifest {path}: {error}") from error

    if manifest.get("version") != 1:
        raise FetchError("Unsupported or missing manifest version")

    sources = manifest.get("source")

    if not isinstance(sources, list):
        raise FetchError("Manifest must contain [[source]] entries")

    names = set()

    for source in sources:
        name = source.get("name")
        directory = source.get("directory")

        if not isinstance(name, str) or not name:
            raise FetchError("Source is missing a valid 'name'")

        if not isinstance(directory, str) or not directory:
            raise FetchError(f"{name}: source is missing a valid 'directory'")

        if name in names:
            raise FetchError(f"Duplicate source name: {name}")

        names.add(name)

        directory = Path(directory)

        if directory.is_absolute() or ".." in directory.parts:
            raise FetchError(
                f"Invalid source directory for {name}: {directory}"
            )

        is_git = "repository" in source or "ref" in source
        is_archive = "url" in source or "sha256" in source or "sha512" in source

        if is_git == is_archive:
            raise FetchError(
                f"{name}: source must be either a Git source "
                "or an archive source"
            )

        if is_git:
            for field in ("repository", "ref"):
                if not isinstance(source.get(field), str) or not source[field]:
                    raise FetchError(
                        f"{name}: Git source is missing a valid '{field}'"
                    )

        else:
            url = source.get("url")
            if not isinstance(url, str) or not url.startswith("https://"):
                raise FetchError(
                    f"{name}: archive source must have an HTTPS URL"
                )

            hashes = [
                (algorithm, source[algorithm])
                for algorithm in ("sha256", "sha512")
                if algorithm in source
            ]

            if len(hashes) != 1:
                raise FetchError(
                    f"{name}: archive source must specify exactly one "
                    "of 'sha256' or 'sha512'"
                )

            algorithm, digest = hashes[0]
            if not isinstance(digest, str) or not re.fullmatch(
                r"[0-9a-fA-F]{%s}" % (64 if algorithm == "sha256" else 128),
                digest,
            ):
                raise FetchError(
                    f"{name}: invalid {algorithm.upper()} checksum"
                )

    return sources


def verify_existing(source: dict, destination: Path) -> None:
    name = source["name"]

    if not (destination / ".git").is_dir():
        raise FetchError(
            f"{name}: {destination} already exists but is not a Git checkout"
        )

    repository = run_git(
        "config", "--get", "remote.origin.url", cwd=destination
    )

    if repository != source["repository"]:
        raise FetchError(
            f"{name}: existing checkout has a different origin:\n"
            f"  Expected: {source['repository']}\n"
            f"  Found:    {repository}"
        )

    changes = run_git(
        "status", "--porcelain", "--untracked-files=all",
        cwd=destination,
    )

    if changes:
        raise FetchError(
            f"{name}: existing checkout contains local changes.\n"
            "Not touching it."
        )

    expected = run_git(
        "rev-parse", f"refs/tags/{source['ref']}^{{commit}}",
        cwd=destination,
    )

    actual = run_git("rev-parse", "HEAD", cwd=destination)

    if actual != expected:
        raise FetchError(
            f"{name}: existing checkout is not at the requested tag.\n"
            f"  Expected: {expected}\n"
            f"  Found:    {actual}"
        )

    print(f"[skip] {name}: already at {actual}")


def verify_archive_existing(source: dict, destination: Path) -> None:
    name = source["name"]
    marker = destination.parent / f".{destination.name}.windows-devkit-source"

    algorithm = "sha256" if "sha256" in source else "sha512"
    expected = f"{source['url']}\n{algorithm}:{source[algorithm].lower()}\n"
    legacy = f"{source['url']}\n{source[algorithm].lower()}\n"

    if not destination.is_dir() or not marker.is_file():
        raise FetchError(
            f"{name}: {destination} already exists but is not a "
            "verified archive source"
        )

    try:
        actual = marker.read_text(encoding="utf-8")
    except OSError as error:
        raise FetchError(
            f"{name}: could not read archive verification marker: {error}"
        ) from error

    if actual not in (expected, legacy):
        raise FetchError(
            f"{name}: existing archive source does not match the manifest"
        )

    print(f"[skip] {name}: archive already verified")


def fetch_archive(source: dict, destination: Path) -> None:
    name = source["name"]
    marker = destination.parent / f".{destination.name}.windows-devkit-source"

    print(f"[fetch] {name} ({source['url']})")

    SOURCE_ROOT.mkdir(parents=True, exist_ok=True)

    # Download and extract in a temporary directory so failures never
    # leave a partially populated source directory.
    with tempfile.TemporaryDirectory(
        prefix=f"{name}-",
        dir=SOURCE_ROOT,
    ) as temporary:
        temporary = Path(temporary)
        archive = temporary / "source-archive"
        extracted = temporary / "extracted"

        print(f"[download] {name}")

        with archive.open("wb") as output:
            download(name, source["url"], output)

        print(f"[verify] {name}")

        algorithm = "sha256" if "sha256" in source else "sha512"
        digest = hashlib.new(algorithm)

        with archive.open("rb") as file:
            for chunk in iter(lambda: file.read(1024 * 1024), b""):
                digest.update(chunk)

        actual = digest.hexdigest()
        expected = source[algorithm].lower()

        if actual != expected:
            raise FetchError(
                f"{name}: {algorithm.upper()} checksum mismatch\n"
                f"  Expected: {expected}\n"
                f"  Actual:   {actual}"
            )

        print(f"[extract] {name}")

        extracted.mkdir()

        try:
            with tarfile.open(archive, mode="r:*") as tar:
                tar.extractall(path=extracted, filter="data")
        except (OSError, tarfile.TarError, ValueError) as error:
            raise FetchError(
                f"{name}: archive extraction failed: {error}"
            ) from error

        source_directory = (
            extracted if source["directory"] == "."
            else extracted / source["directory"]
        )

        if not source_directory.is_dir():
            raise FetchError(
                f"{name}: archive does not contain the expected "
                f"directory '{source['directory']}'"
            )

        if destination.exists() or marker.exists():
            raise FetchError(
                f"{name}: destination appeared during extraction"
            )

        shutil.move(str(source_directory), str(destination))

        marker.write_text(
            f"{source['url']}\n{algorithm}:{expected}\n",
            encoding="utf-8",
        )

    print(f"[done]  {name}: {algorithm.upper()} verified")


def fetch_source(source: dict) -> None:
    directory = source["directory"]
    destination = SOURCE_ROOT / (
        source["name"] if directory == "." else directory
    )

    if "url" in source:
        if destination.exists():
            verify_archive_existing(source, destination)
            return

        fetch_archive(source, destination)
        return

    if destination.exists():
        verify_existing(source, destination)
        return

    name = source["name"]

    print(f"[fetch] {name} ({source['ref']})")

    SOURCE_ROOT.mkdir(parents=True, exist_ok=True)

    # Clone somewhere temporary so a failed clone never leaves a
    # partially populated checkout at the final destination.
    with tempfile.TemporaryDirectory(
        prefix=f"{name}-",
        dir=SOURCE_ROOT,
    ) as temporary:
        checkout = Path(temporary) / "checkout"

        run_git(
            "-c", "core.autocrlf=false",
            "clone",
            "--depth", "1",
            "--single-branch",
            "--branch", source["ref"],
            source["repository"],
            str(checkout),
        )

        commit = run_git("rev-parse", "HEAD", cwd=checkout)

        # Detach HEAD so the checkout is explicitly pinned to the tag.
        run_git("checkout", "--detach", "HEAD", cwd=checkout)

        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(checkout), str(destination))

    print(f"[done]  {name}: {commit}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Fetch pinned windows-devkit source repositories."
    )

    parser.add_argument(
        "--manifest",
        type=Path,
        required=True,
        help="Path to the source manifest.",
    )

    args = parser.parse_args()

    manifest_path = args.manifest
    if not manifest_path.is_absolute():
        manifest_path = ROOT / manifest_path

    try:
        sources = load_manifest(manifest_path)

        for source in sources:
            fetch_source(source)

    except FetchError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
