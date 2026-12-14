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
	echo "=== CRT files in target sysroot ==="
	find "$sysroot" -type f \( \
		-name "crt2.o" -o \
		-name "libmingw32.a" -o \
		-name "libmingwex.a" -o \
		-name "libmsvcrt.a" -o \
		-name "libucrt.a" \
	\) -print

	echo "=== Stage-two compiler search configuration ==="
	"$build/prev-gcc/xg++" -print-sysroot
	"$build/prev-gcc/xg++" -print-search-dirs
	"$build/prev-gcc/xg++" -print-prog-name=ld

	echo "=== libcody config.log ==="
	if [[ -f "$build/libcody/config.log" ]]; then
		tail -n 150 "$build/libcody/config.log"
	else
		echo "libcody config.log not found"
	fi

	echo "=== Missing GCC source input ==="
	ls -l "$src/libcpp/include/line-map.h" || true

	exit 1
fi
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
