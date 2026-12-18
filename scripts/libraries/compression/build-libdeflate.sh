#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/libdeflate"
build="$root/build/dependencies/libdeflate"
prefix="$root/build/dependencies/install/libdeflate"

mkdir -p "$build"

cmake -S "$src" -B "$build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DLIBDEFLATE_BUILD_STATIC_LIB=ON \
	-DLIBDEFLATE_BUILD_SHARED_LIB=ON \
	-DLIBDEFLATE_BUILD_GZIP=ON \
	-DLIBDEFLATE_BUILD_TESTS=OFF \
	-DLIBDEFLATE_INSTALL=ON

cmake --build "$build" \
	--parallel "$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

cmake --install "$build"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
