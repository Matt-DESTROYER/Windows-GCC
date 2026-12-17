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
	-DBUILD_SHARED_LIBS=ON \
	-DFT_DISABLE_BZIP2=ON \
	-DFT_DISABLE_PNG=ON \
	-DFT_DISABLE_HARFBUZZ=ON \
	-DFT_DISABLE_BROTLI=ON

cmake --build "$build" --parallel
cmake --install "$build"
