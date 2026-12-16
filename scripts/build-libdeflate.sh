#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/libdeflate"
build="$root/build/libdeflate"
prefix="$root/build/dependencies/install/libdeflate"

jobs="$(( $(nproc) / 2 ))"
(( jobs > 0 )) || jobs=1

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

cmake --build "$build" --parallel "$jobs"
cmake --install "$build"
