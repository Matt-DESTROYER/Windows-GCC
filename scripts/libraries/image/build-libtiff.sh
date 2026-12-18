#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/libtiff"
build="$root/build/libtiff"
prefix="$root/build/dependencies/install/libtiff"

ls build/dependencies/install/libjpeg-turbo/lib

cmake -S "$src" -B "$build" \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DZLIB_INCLUDE_DIR="$root/build/dependencies/install/zlib/include" \
	-DZLIB_LIBRARY="$root/build/dependencies/install/zlib/lib/libz.a" \
	-DJPEG_INCLUDE_DIR="$root/build/dependencies/install/libjpeg-turbo/include" \
	-DJPEG_LIBRARY="$root/build/dependencies/install/libjpeg-turbo/lib/libjpeg.dll.a" \
	-DZSTD_INCLUDE_DIR="$root/build/dependencies/install/zstd/include" \
	-DZSTD_LIBRARY="$root/build/dependencies/install/zstd/lib/libzstd.a" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=ON \
	-Dtiff-tools=OFF \
	-Dtiff-tests=OFF \
	-Dtiff-contrib=OFF \
	-Dtiff-docs=OFF

cmake --build "$build" --parallel
cmake --install "$build"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
