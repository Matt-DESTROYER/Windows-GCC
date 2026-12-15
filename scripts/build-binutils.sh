#!/bin/bash
set -e

target=x86_64-w64-mingw32
prefix="$PWD/dist"
sysroot="$prefix/$target"
stage="$PWD/build/stage/binutils"
install="$PWD/build/install/binutils"

mkdir -p build/binutils
cd build/binutils

rm -rf "$stage"

LDFLAGS="-static"  \
LIBS="-lzstd -lz" \
MAKEINFO=true ../../work/sources/binutils-gdb/configure \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--with-sysroot="$sysroot" \
	--disable-nls \
	--disable-werror \
	--disable-gdb \
	--disable-sim \
	--disable-gprofng \
	--disable-shared \
	--enable-static \
	--enable-plugins \
	--with-static-standard-libraries \
	--with-system-zlib \
	--with-zstd=yes

make MAKEINFO=true -j"$(($(nproc) / 2))"
make MAKEINFO=true install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
