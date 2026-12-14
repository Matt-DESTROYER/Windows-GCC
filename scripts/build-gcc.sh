#!/bin/bash
set -e

target=x86_64-w64-mingw32
root="$PWD"
prefix="$root/dist"
sysroot="$prefix/$target"
src="$root/work/sources/gcc"
build="$root/build/gcc"

# use the tools we built
export PATH="$prefix/bin:$PATH"

mkdir -p "$build"
cd "$build"

"$src/configure" \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--with-sysroot="$sysroot" \
	--with-native-system-header-dir=/include \
	--enable-languages=c,c++ \
	--disable-multilib \
	--enable-threads=win32 \
	--disable-nls

make -j2
make install
