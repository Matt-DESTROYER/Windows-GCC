
#!/usr/bin/env python3

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
import tomllib

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / "sources" / "sources.toml"
SOURCE_ROOT = ROOT / "work" / "sources"


class FetchError(Exception):
    pass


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
        for field in ("name", "repository", "ref", "directory"):
            if not isinstance(source.get(field), str) or not source[field]:
                raise FetchError(f"Source is missing a valid '{field}'")

        name = source["name"]
        directory = Path(source["directory"])

        if name in names:
            raise FetchError(f"Duplicate source name: {name}")

        names.add(name)

        if directory.is_absolute() or ".." in directory.parts:
            raise FetchError(
                f"Invalid checkout directory for {name}: {directory}"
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


def fetch_source(source: dict) -> None:
    name = source["name"]
    destination = SOURCE_ROOT / source["directory"]

    if destination.exists():
        verify_existing(source, destination)
        return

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
        description="Fetch pinned Windows-GCC source repositories."
    )

    parser.add_argument(
        "--manifest",
        type=Path,
        default=DEFAULT_MANIFEST,
        help="Path to the source manifest.",
    )

    parser.add_argument(
        "--only",
        action="append",
        metavar="NAME",
        help="Fetch only this source (can be specified multiple times).",
    )

    args = parser.parse_args()

    try:
        sources = load_manifest(args.manifest)

        if args.only:
            requested = set(args.only)
            known = {source["name"] for source in sources}
            unknown = requested - known

            if unknown:
                raise FetchError(
                    f"Unknown source(s): {', '.join(sorted(unknown))}"
                )

            sources = [
                source for source in sources
                if source["name"] in requested
            ]

        for source in sources:
            fetch_source(source)

    except FetchError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
