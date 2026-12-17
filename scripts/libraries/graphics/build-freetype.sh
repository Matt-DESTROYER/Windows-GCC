#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/freetype"
build="$root/build/freetype"
prefix="$root/build/dependencies/install/freetype"

cmake -S "$src" -B "$build" \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_PREFIX_PATH="$root/build/dependencies/install/zlib" \
	-DZLIB_INCLUDE_DIR="$root/build/dependencies/install/zlib/include" \
	-DZLIB_LIBRARY="$root/build/dependencies/install/zlib/lib/libz.a" \
	-DFT_REQUIRE_ZLIB=ON \
	-DBUILD_SHARED_LIBS=ON \
	-DFT_DISABLE_BZIP2=ON \
	-DFT_DISABLE_PNG=OFF \
	-DPNG_PNG_INCLUDE_DIR="$root/build/dependencies/install/libpng/include" \
	-DPNG_LIBRARY="$root/build/dependencies/install/libpng/lib/libpng16.a" \
	-DFT_DISABLE_HARFBUZZ=ON \
	-DFT_DISABLE_BROTLI=ON

cmake --build "$build" --parallel
cmake --install "$build"
