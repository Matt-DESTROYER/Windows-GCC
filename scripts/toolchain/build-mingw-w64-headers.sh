#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

sysroot="$root/dist/$target"
stage="$root/build/stage/mingw-w64-headers"
install="$root/build/install/mingw-w64-headers"

mkdir -p "$root/build/mingw-w64-headers"
cd "$root/build/mingw-w64-headers"

rm -rf "$stage" "$install"

"$root/work/sources/mingw-w64/mingw-w64-headers/configure" \
	--build="$target" \
	--host="$target" \
	--prefix="$sysroot" \
	--enable-sdk=all \
	--with-default-msvcrt=ucrt

make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$sysroot/." "$install/"
