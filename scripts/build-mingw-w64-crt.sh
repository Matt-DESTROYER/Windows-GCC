#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

sysroot="$root/dist/$target"
stage="$root/build/stage/mingw-w64-crt"
install="$root/build/install/mingw-w64-crt"

export PATH="$root/build/install/binutils/bin:$PATH"

mkdir -p "$root/build/mingw-w64-crt"
cd "$root/build/mingw-w64-crt"

rm -rf "$stage" "$install"

"$root/work/sources/mingw-w64/mingw-w64-crt/configure" \
	--build="$target" \
	--host="$target" \
	--prefix="$sysroot" \
	--with-sysroot="$sysroot" \
	--with-default-msvcrt=ucrt

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$sysroot/." "$install/"
