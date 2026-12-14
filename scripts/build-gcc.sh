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
	--with-as="$root/build/install/binutils/bin/as.exe" \
	--with-ld="$root/build/install/binutils/bin/ld.exe" \
	--with-windres="$root/build/install/binutils/bin/windres.exe" \
	--with-build-time-tools="$root/build/install/binutils/bin" \
	--with-gmp="$gmp" \
	--with-mpfr="$mpfr" \
	--with-mpc="$mpc" \
	--with-isl="$isl" \
	--with-pkgversion="Windows-GCC" \
	--with-bugurl="https://github.com/Matt-DESTROYER/Windows-GCC/issues" \
	--enable-languages=c,c++ \
	--disable-multilib \
	--enable-threads=win32 \
	--disable-nls

if ! make -j2; then
	echo "=== Stage 1 compiler ==="
	"$build/gcc/xg++" -print-sysroot

	echo "=== Previous-stage compiler ==="
	"$build/prev-gcc/xg++" -print-sysroot

	echo "=== Stage 1 CRT resolution ==="
	"$build/gcc/xg++" -print-file-name=crt2.o

	echo "=== Previous-stage CRT resolution ==="
	"$build/prev-gcc/xg++" -print-file-name=crt2.o

	exit 1
fi
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
