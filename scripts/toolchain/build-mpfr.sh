#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

src="$root/work/sources/mpfr-4.2.2"
build="$root/build/dependencies/mpfr"
prefix="$root/build/dependencies/install/mpfr"
gmp_prefix="$root/build/dependencies/install/gmp"

mkdir -p "$build"
cd "$build"

CC=gcc "$src/configure" \
	--build="$target" \
	--prefix="$prefix" \
	--with-gmp="$gmp_prefix" \
	--enable-static \
	--disable-shared

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

bash "$root/scripts/install-license.sh" "$src" "$prefix"
