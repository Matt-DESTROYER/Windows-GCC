#!/bin/bash
set -e

target=x86_64-w64-mingw32
sysroot="$PWD/dist/$target"

mkdir -p build/mingw-w64-headers
cd build/mingw-w64-headers

../../work/sources/mingw-w64/mingw-w64-headers/configure \
	--build=$target \
	--host=$target \
	--prefix="$sysroot" \
	--enable-sdk=all \
	--with-default-msvcrt=ucrt

make install
