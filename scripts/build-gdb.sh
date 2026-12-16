#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

prefix="$root/dist"
stage="$root/build/stage/gdb"
install="$root/build/install/gdb"

src="$root/work/sources/binutils-gdb"
build="$root/build/gdb"

zlib="$root/build/dependencies/install/zlib"
zstd="$root/build/dependencies/install/zstd"
ncurses="$root/build/dependencies/install/ncurses"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

CPPFLAGS="-DNCURSES_STATIC -I$ncurses/include/ncursesw -I$ncurses/include -I$zlib/include -I$zstd/include" \
CFLAGS="-DNCURSES_STATIC -I$ncurses/include/ncursesw -I$ncurses/include -I$zlib/include -I$zstd/include" \
CXXFLAGS="-DNCURSES_STATIC -I$ncurses/include/ncursesw -I$ncurses/include -I$zlib/include -I$zstd/include" \
LDFLAGS="-L$ncurses/lib -L$zstd/lib -L$zlib/lib -static" \
LIBS="-lncursesw -lzstd -lz" \
PKG_CONFIG_PATH="$zstd/lib/pkgconfig" \
MAKEINFO=true \
"$src/configure" \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--disable-nls \
	--disable-werror \
	--disable-binutils \
	--disable-gas \
	--disable-ld \
	--disable-gold \
	--disable-gprof \
	--disable-sim \
	--disable-shared \
	--enable-static \
	--with-static-standard-libraries \
	--with-system-zlib \
	--with-zstd=yes \
	--with-gmp="$root/build/dependencies/install/gmp" \
	--with-mpfr="$root/build/dependencies/install/mpfr" \
	--with-xxhash=no \
	--without-python \
	--without-guile \
	--without-babeltrace \
	--without-debuginfod \
	--disable-rpath

make MAKEINFO=true -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make MAKEINFO=true install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
