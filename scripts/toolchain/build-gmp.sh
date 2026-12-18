#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

src="$root/work/sources/gmp-6.3.0"
build="$root/build/dependencies/gmp"
prefix="$root/build/dependencies/install/gmp"

mkdir -p "$build"
cd "$build"

CC=gcc CFLAGS="-std=gnu17" \
		../../../work/sources/gmp-6.3.0/configure \
	--build="$target" \
	--prefix="$prefix" \
	--enable-static \
	--disable-shared

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

bash "$root/scripts/install-license.sh" "$src" "$prefix"
