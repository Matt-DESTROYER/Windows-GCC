#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/zstd"
build="$root/build/dependencies/zstd"
prefix="$root/build/dependencies/install/zstd"

mkdir -p "$build"

make -C "$src" -j"$(($(nproc) / 2))" \
	CC=gcc \
	PREFIX="$prefix" \
	DESTDIR= \
	lib-release

make -C "$src" \
	CC=gcc \
	PREFIX="$prefix" \
	DESTDIR= \
	install-static install-includes

mkdir -p "$prefix/bin" "$prefix/lib"

cp "$src/lib/dll/libzstd.dll" "$prefix/bin/"
cp "$src/lib/dll/libzstd.dll.a" "$prefix/lib/"
