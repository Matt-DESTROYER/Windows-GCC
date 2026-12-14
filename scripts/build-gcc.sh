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

gmp="$root/build/dependencies/install/gmp"
mpfr="$root/build/dependencies/install/mpfr"
mpc="$root/build/dependencies/install/mpc"
isl="$root/build/dependencies/install/isl"

# use the tools we built
export PATH="$root/build/install/binutils/bin:$PATH"

cd "$src"
./contrib/gcc_update --touch

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

../../work/sources/gcc/configure \
	--build="$target" \
	--host="$target" \
	--target="$target" \
	--prefix="$prefix" \
	--with-sysroot="$sysroot" \
	--with-native-system-header-dir=/include \
	--with-gmp="$gmp" \
	--with-mpfr="$mpfr" \
	--with-mpc="$mpc" \
	--with-isl="$isl" \
	--enable-languages=c,c++ \
	--disable-multilib \
	--enable-threads=win32 \
	--disable-nls

if ! make -j2; then
	echo "=== Missing GCC source input ==="
	ls -l "$src/libcpp/include/line-map.h" || true

	echo "=== Git tracking information ==="
	git -C "$src" ls-files --stage libcpp/include/line-map.h

	echo "=== gengtype input reference ==="
	grep -n -F "line-map.h" "$build/gcc/gtyp-input.list" || true

	exit 1
fi
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
