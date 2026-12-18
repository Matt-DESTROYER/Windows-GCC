#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

src="$root/work/sources/mpc-1.3.1"
build="$root/build/dependencies/mpc"
prefix="$root/build/dependencies/install/mpc"
gmp_prefix="$root/build/dependencies/install/gmp"
mpfr_prefix="$root/build/dependencies/install/mpfr"

mkdir -p "$build"
cd "$build"

CC=gcc "$src/configure" \
	--build="$target" \
	--prefix="$prefix" \
	--with-gmp="$gmp_prefix" \
	--with-mpfr="$mpfr_prefix" \
	--enable-static \
	--disable-shared

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

bash "$root/scripts/install-license.sh" "$src" "$prefix"
