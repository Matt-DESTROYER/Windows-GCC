#!/bin/bash
# usage: build-cmake-both.sh <name> <source-dir> [extra cmake args...]
# Optional env: LICENSE_DIR=<dir> if the license isn't in <source-dir>.
set -euo pipefail

name="$1"
src="$2"
shift 2

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
prefix="$root/build/dependencies/install/$name"
build_root="$root/build/dependencies/$name"
jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

rm -rf "$prefix"
mkdir -p "$build_root"

for kind in shared static; do
	shared=OFF
	[ "$kind" = shared ] && shared=ON

	build="$build_root/$kind"

	cmake -S "$src" -B "$build" -G Ninja \
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$prefix" \
		-DCMAKE_INSTALL_BINDIR=bin \
		-DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_SHARED_LIBS="$shared" \
		"$@"

	cmake --build "$build" --parallel "$jobs"
	cmake --install "$build"
done

bash "$root/scripts/install-license.sh" "${LICENSE_DIR:-$src}" "$prefix"
