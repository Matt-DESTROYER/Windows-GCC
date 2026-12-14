#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/mpc-1.3.1"
build="$root/build/dependencies/mpc"
prefix="$root/build/dependencies/install"

mkdir -p "$build"
cd "$build"

CC=gcc "$src/configure" \
	--build="$target" \
	--prefix="$prefix" \
	--with-gmp="$prefix" \
	--with-mpfr="$prefix" \
	--enable-static \
	--disable-shared

make -j"${JOBS:-2}"
make install
