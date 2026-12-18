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
xxhash="$root/build/dependencies/install/xxhash"
gmp="$root/build/dependencies/install/gmp"
mpfr="$root/build/dependencies/install/mpfr"
expat="$root/build/dependencies/install/expat"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

CFLAGS="-DNCURSES_STATIC" \
CXXFLAGS="-DNCURSES_STATIC" \
CPPFLAGS="-DNCURSES_STATIC -DXML_STATIC -I$ncurses/include/ncursesw -I$ncurses/include -I$zlib/include -I$zstd/include -I$xxhash/include -I$expat/include" \
LDFLAGS="-L$ncurses/lib -L$zstd/lib -L$zlib/lib -L$xxhash/lib -L$expat/lib -static -Wl,--allow-multiple-definition" \
LIBS="-lncursesw -lzstd -lz -lexpat" \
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
	--with-gmp="$gmp" \
	--with-mpfr="$mpfr" \
	--with-expat="$expat" \
	--with-xxhash=yes \
	--with-libxxhash-prefix="$xxhash" \
	--with-libxxhash-type=static \
	--without-python \
	--without-guile \
	--without-babeltrace \
	--without-debuginfod \
	--disable-rpath \
	--enable-tui \
	--with-curses

make MAKEINFO=true -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make MAKEINFO=true install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
