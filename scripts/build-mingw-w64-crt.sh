#!/bin/bash
set -e

target=x86_64-w64-mingw32
sysroot="$PWD/dist/$target"

# use the tools we built
export PATH="$PWD/build/install/binutils/bin:$PATH"

mkdir -p build/mingw-w64-crt
cd build/mingw-w64-crt

../../work/sources/mingw-w64/mingw-w64-crt/configure \
	--build="$target" \
	--host="$target" \
	--prefix="$sysroot" \
	--with-sysroot="$sysroot" \
	--with-default-msvcrt=ucrt

make -j2
make install
