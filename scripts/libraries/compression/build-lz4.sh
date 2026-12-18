#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/lz4"
build="$root/build/dependencies/lz4"
prefix="$root/build/dependencies/install/lz4"

mkdir -p "$build"

cmake -S "$src/build/cmake" -B "$build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=ON \
	-DBUILD_STATIC_LIBS=ON \
	-DLZ4_BUILD_CLI=ON

cmake --build "$build" \
	--parallel "$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

cmake --install "$build"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
