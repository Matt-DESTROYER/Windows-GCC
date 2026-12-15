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

# GCC for MinGW searches <sysroot>/mingw/...
mkdir -p "$sysroot/mingw"
cp -a "$sysroot/include" "$sysroot/lib" "$sysroot/mingw/"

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
	--disable-nls \
	--disable-bootstrap

mkdir -p "$build/$target"
cp -a "$sysroot/." "$build/$target/"

if ! make -j2; then
	ls -la "$build/$target" "$build/$target/mingw/lib" 2>&1 | head -40
	"$build/prev-gcc/xgcc.exe" -print-search-dirs

	echo "=== libcody config.log ==="
	if [[ -f "$build/libcody/config.log" ]]; then
		tail -n 200 "$build/libcody/config.log"
	else
		echo "libcody config.log not found"
	fi

	echo "=== Previous-stage compiler ==="
	if [[ -f "$build/prev-gcc/xgcc.exe" ]]; then
		"$build/prev-gcc/xgcc.exe" -print-sysroot || true
		"$build/prev-gcc/xgcc.exe" -print-file-name=crt2.o || true
	elif [[ -f "$build/prev-gcc/xgcc" ]]; then
		"$build/prev-gcc/xgcc" -print-sysroot || true
		"$build/prev-gcc/xgcc" -print-file-name=crt2.o || true
	else
		echo "Previous-stage xgcc not found"
	fi

	exit 1
fi
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
