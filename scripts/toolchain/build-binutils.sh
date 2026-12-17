#!/bin/bash
set -e

target=x86_64-w64-mingw32
prefix="$PWD/dist"
sysroot="$prefix/$target"
stage="$PWD/build/stage/binutils"
install="$PWD/build/install/binutils"

zlib="$PWD/build/dependencies/install/zlib"
zstd="$PWD/build/dependencies/install/zstd"

mkdir -p build/binutils
cd build/binutils

rm -rf "$stage"

CPPFLAGS="-I$zlib/include -I$zstd/include" \
LDFLAGS="-L$zstd/lib -L$zlib/lib -static" \
LIBS="-lzstd -lz" \
PKG_CONFIG_PATH="$zstd/lib/pkgconfig" \
MAKEINFO=true \
../../work/sources/binutils-gdb/configure \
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

make MAKEINFO=true -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make MAKEINFO=true install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
