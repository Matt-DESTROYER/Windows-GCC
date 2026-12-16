#!/bin/bash
set -euo pipefail

root="$PWD"

prefix="$root/dist"
stage="$root/build/stage/cmake"
install="$root/build/install/cmake"

src="$root/work/sources/cmake-4.5.1"
build="$root/build/cmake"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

LDFLAGS="-static" \
"$src/bootstrap" \
	--prefix="$prefix" \
	--parallel="$jobs" \
	-- \
	-DCMAKE_USE_OPENSSL=OFF

make -j"$jobs"
make install DESTDIR="$stage"

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"
