#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/xz"
build="$root/build/dependencies/xz"
prefix="$root/build/dependencies/install/xz"

mkdir -p "$build"

cmake -S "$src" -B "$build/static" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=OFF \
	-DXZ_NLS=OFF \
	-DXZ_DOXYGEN=OFF

cmake --build "$build/static" \
	--parallel "$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

cmake --install "$build/static"

cmake -S "$src" -B "$build/shared" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_BINDIR=bin \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=ON \
	-DXZ_NLS=OFF \
	-DXZ_DOXYGEN=OFF

cmake --build "$build/shared" \
	--parallel "$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

cmake --install "$build/shared"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
