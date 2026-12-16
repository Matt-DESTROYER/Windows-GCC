#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/xz"
build="$root/build/xz"
prefix="$root/build/dependencies/install/xz"

jobs="$(( $(nproc) / 2 ))"
(( jobs > 0 )) || jobs=1

mkdir -p "$prefix"

build_variant() {
	local name="$1"
	local shared="$2"
	local build_dir="$build/$name"

	cmake -S "$src" -B "$build_dir" -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$prefix" \
		-DCMAKE_INSTALL_BINDIR=bin \
		-DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_SHARED_LIBS="$shared" \
		-DXZ_NLS=OFF \
		-DXZ_DOXYGEN=OFF

	cmake --build "$build_dir" --parallel "$jobs"
	cmake --install "$build_dir"
}

build_variant static OFF
build_variant shared ON
