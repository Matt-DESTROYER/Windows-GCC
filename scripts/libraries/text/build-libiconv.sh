#!/bin/bash
set -euo pipefail

root="$PWD"

src="$root/work/sources/libiconv-1.19.1"
build="$root/build/libiconv"
prefix="$root/build/dependencies/install/libiconv"

mkdir -p "$build"
cd "$build"

rm -rf "$prefix"

"$src/configure" \
	--host=x86_64-w64-mingw32 \
	--prefix="$prefix" \
	--enable-shared \
	--enable-static \
	--enable-relocatable \
	--disable-rpath \
	--disable-nls

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

bash "$root/scripts/install-license.sh" "$src" "$prefix"
