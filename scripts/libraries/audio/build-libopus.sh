#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/opus"
build="$root/build/libopus"
prefix="$root/build/dependencies/install/libopus"

cmake -S "$src" -B "$build" \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=ON \
	-DOPUS_BUILD_SHARED_LIBRARY=ON \
	-DOPUS_BUILD_TESTING=OFF \
	-DOPUS_BUILD_PROGRAMS=OFF

cmake --build "$build" --parallel
cmake --install "$build"
