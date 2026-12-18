#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/freetype"
zlib="$root/build/dependencies/install/zlib"
png="$root/build/dependencies/install/libpng"

bash "$root/scripts/build-cmake-both.sh" freetype "$src" \
	-DCMAKE_PREFIX_PATH="$zlib" \
	-DZLIB_INCLUDE_DIR="$zlib/include" \
	-DZLIB_LIBRARY="$zlib/lib/libz.a" \
	-DFT_REQUIRE_ZLIB=ON \
	-DFT_DISABLE_BZIP2=ON \
	-DFT_DISABLE_PNG=OFF \
	-DPNG_PNG_INCLUDE_DIR="$png/include" \
	-DPNG_LIBRARY="$png/lib/libpng16.a" \
	-DFT_DISABLE_HARFBUZZ=ON \
	-DFT_DISABLE_BROTLI=ON

bash "$root/scripts/install-license.sh" "$src" "$prefix"
