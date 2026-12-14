#!/bin/bash
set -e

target=x86_64-w64-mingw32
root="$PWD"
prefix="$root/dist"
sysroot="$prefix/$target"
src="$root/work/sources/gcc"
build="$root/build/gcc"

gmp="$root/build/dependencies/install/gmp"
mpfr="$root/build/dependencies/install/mpfr"
mpc="$root/build/dependencies/install/mpc"
isl="$root/build/dependencies/install/isl"

# use the tools we built
export PATH="$root/build/install/binutils/bin:$PATH"

mkdir -p "$build"
cd "$build"

"$src/configure" \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--with-sysroot="$sysroot" \
	--with-native-system-header-dir=/include \
	--with-gmp="$gmp" \
	--with-mpfr="$mpfr" \
	--with-mpc="$mpc" \
	--with-isl="$isl" \
	--enable-languages=c,c++ \
	--disable-multilib \
	--enable-threads=win32 \
	--disable-nls

make -j2
make install
