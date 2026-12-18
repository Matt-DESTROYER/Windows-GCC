#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/libjpeg-turbo"
build="$root/build/libjpeg-turbo"
prefix="$root/build/dependencies/install/libjpeg-turbo"

cmake -S "$src" -B "$build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DENABLE_SHARED=ON \
	-DENABLE_STATIC=ON \
	-DWITH_TURBOJPEG=ON \
	-DWITH_TESTS=OFF

cmake --build "$build" --parallel
cmake --install "$build"
bash "$root/scripts/install-license.sh" "$src" "$prefix"
