#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/zstd"
prefix="$root/build/dependencies/install/zstd"

make -C "$src" -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))" \
	CC=gcc \
	TARGET_SYSTEM=Windows \
	PREFIX="$prefix" \
	DESTDIR= \
	lib-release

make -C "$src/lib" \
	CC=gcc \
	TARGET_SYSTEM=Windows \
	PREFIX="$prefix" \
	DESTDIR= \
	install-static install-includes

mkdir -p "$prefix/bin" "$prefix/lib"

cp "$src/lib/dll/libzstd.dll" "$prefix/bin/"
cp "$src/lib/dll/libzstd.dll.a" "$prefix/lib/"
