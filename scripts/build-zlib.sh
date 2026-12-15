#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/zlib"
build="$root/build/dependencies/zlib"
prefix="$root/build/dependencies/install/zlib"

mkdir -p "$build"
cd "$build"

CC=gcc "$src/configure" \
	--prefix="$prefix" \
	--shared

make -j"$(($(nproc) / 2))"
make install
