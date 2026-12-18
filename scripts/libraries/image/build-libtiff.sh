#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/libtiff"
deps="$root/build/dependencies/install"

bash "$root/scripts/build-cmake-both.sh" libtiff "$src" \
	-DZLIB_INCLUDE_DIR="$deps/zlib/include" \
	-DZLIB_LIBRARY="$deps/zlib/lib/libz.a" \
	-DJPEG_INCLUDE_DIR="$deps/libjpeg-turbo/include" \
	-DJPEG_LIBRARY="$deps/libjpeg-turbo/lib/libjpeg.a" \
	-DZSTD_INCLUDE_DIR="$deps/zstd/include" \
	-DZSTD_LIBRARY="$deps/zstd/lib/libzstd.a" \
	-Dtiff-tools=OFF \
	-Dtiff-tests=OFF \
	-Dtiff-contrib=OFF \
	-Dtiff-docs=OFF
