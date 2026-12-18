#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/SDL"
build="$root/build/sdl3"
prefix="$root/build/dependencies/install/sdl3"

cmake -S "$src" -B "$build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DSDL_SHARED=ON \
	-DSDL_STATIC=ON \
	-DSDL_TESTS=OFF \
	-DSDL_EXAMPLES=OFF

cmake --build "$build" --parallel
cmake --install "$build"
bash "$root/scripts/install-license.sh" "$src" "$prefix"
