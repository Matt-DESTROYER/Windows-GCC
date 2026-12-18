#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$PWD"

prefix="$root/dist"
sysroot="$prefix/$target"

stage="$root/build/stage/gcc"
install="$root/build/install/gcc"

src="$root/work/sources/gcc"
build="$root/build/gcc"

zlib="$PWD/build/dependencies/install/zlib"
zstd="$PWD/build/dependencies/install/zstd"
gmp="$root/build/dependencies/install/gmp"
mpfr="$root/build/dependencies/install/mpfr"
mpc="$root/build/dependencies/install/mpc"
isl="$root/build/dependencies/install/isl"
libiconv="$root/build/dependencies/install/libiconv"

# use the tools we built
export PATH="$root/build/install/binutils/bin:$PATH"

cd "$src"
./contrib/gcc_update --touch

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

# GCC for MinGW searches <sysroot>/mingw/...
mkdir -p "$sysroot/mingw"
cp -a "$sysroot/include" "$sysroot/lib" "$sysroot/mingw/"

CPPFLAGS="-I$zlib/include -I$zstd/include -I$libiconv/include" \
LDFLAGS="-L$zlib/lib -L$zstd/lib -L$libiconv/lib -static" \
../../work/sources/gcc/configure \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--with-sysroot="$sysroot" \
	--with-native-system-header-dir=/include \
	--with-as="$root/build/install/binutils/bin/as.exe" \
	--with-ld="$root/build/install/binutils/bin/ld.exe" \
	--with-windres="$root/build/install/binutils/bin/windres.exe" \
	--with-build-time-tools="$root/build/install/binutils/bin" \
	--with-system-zlib \
	--with-gmp="$gmp" \
	--with-mpfr="$mpfr" \
	--with-mpc="$mpc" \
	--with-isl="$isl" \
	--with-zstd="$zstd" \
	--with-libiconv-prefix="$libiconv" \
	--with-pkgversion="windows-devkit" \
	--with-bugurl="https://github.com/Matt-DESTROYER/windows-devkit/issues" \
	--enable-languages=c,c++,fortran \
	--disable-multilib \
	--enable-threads=win32 \
	--disable-nls \
	--disable-bootstrap

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
