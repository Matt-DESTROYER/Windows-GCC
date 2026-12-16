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

patch_file="$root/patches/make/0001-fix-c23-getenv-declarations.patch"

if patch --dry-run --silent --reverse -p1 -d "$src" -i "$patch_file"; then
	echo "GNU Make compatibility patch already applied."
else
	patch --batch --forward -p1 -d "$src" -i "$patch_file"
fi

LDFLAGS="-static" \
"$src/configure" \
	--build="$target" \
	--host="$target" \
	--prefix="$prefix" \
	--disable-nls

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
