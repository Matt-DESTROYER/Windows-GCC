#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/vorbis"
build="$root/build/libvorbis"
prefix="$root/build/dependencies/install/libvorbis"
ogg_prefix="$root/build/dependencies/install/libogg"

cmake -S "$src" -B "$build" \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_PREFIX_PATH="$ogg_prefix" \
	-DBUILD_SHARED_LIBS=ON \
	-DBUILD_TESTING=OFF

cmake --build "$build" --parallel
cmake --install "$build"
