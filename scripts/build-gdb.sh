#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

prefix="$root/dist"
stage="$root/build/stage/gdb"
install="$root/build/install/gdb"

src="$root/work/sources/binutils-gdb"
build="$root/build/gdb"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

LDFLAGS="-static" MAKEINFO=true \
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
	--with-gmp="$root/build/dependencies/install/gmp" \
	--with-mpfr="$root/build/dependencies/install/mpfr" \
	--without-python \
	--without-guile \
	--without-babeltrace \
	--without-debuginfod \
	--disable-rpath

make MAKEINFO=true -j"$(($(nproc) / 2))"
make MAKEINFO=true install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
