#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

prefix="$root/dist"
stage="$root/build/stage/make"
install="$root/build/install/make"

src="$root/work/sources/make-4.4.1"
build="$root/build/make"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

"$src/configure" \
	--build="$target" \
	--host="$target" \
	--prefix="$prefix" \
	--disable-nls

make -j2
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
