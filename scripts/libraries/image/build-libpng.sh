#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/libpng-1.6.59"
build="$root/build/libpng"
prefix="$root/build/dependencies/install/libpng"

cmake -S "$src" -B "$build" \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_PREFIX_PATH="$root/build/dependencies/install/zlib" \
	-DBUILD_SHARED_LIBS=ON \
	-DZLIB_INCLUDE_DIR="$root/build/dependencies/install/zlib/include" \
	-DZLIB_LIBRARY="$root/build/dependencies/install/zlib/lib/libz.a" \
	-DPNG_SHARED=ON \
	-DPNG_STATIC=ON \
	-DPNG_TESTS=OFF

cmake --build "$build" --parallel
cmake --install "$build"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
