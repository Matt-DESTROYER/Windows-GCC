#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/openal-soft"
build="$root/build/openal-soft"
prefix="$root/build/dependencies/install/openal-soft"

cmake -S "$src" -B "$build" \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_CXX_MODULE_STD=OFF \
	-DBUILD_SHARED_LIBS=ON \
	-DALSOFT_EXAMPLES=OFF \
	-DALSOFT_UTILS=OFF \
	-DALSOFT_TESTS=OFF

cmake --build "$build" --parallel
cmake --install "$build"
