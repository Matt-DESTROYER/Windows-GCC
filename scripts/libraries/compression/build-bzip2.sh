#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/bzip2-1.0.8"
build="$root/build/dependencies/bzip2"
prefix="$root/build/dependencies/install/bzip2"

mkdir -p "$build" "$prefix/include" "$prefix/lib" "$prefix/bin"
cd "$build"

sources=(
	blocksort
	huffman
	crctable
	randtable
	compress
	decompress
	bzlib
)

objects=()

for file in "${sources[@]}"; do
	gcc -O2 -DNDEBUG -D_FILE_OFFSET_BITS=64 \
		-I"$src" \
		-c "$src/$file.c" \
		-o "$build/$file.o" &

	objects+=("$build/$file.o")
done

wait

# static library
ar rcs "$prefix/lib/libbz2.a" "${objects[@]}"
ranlib "$prefix/lib/libbz2.a"

# shared library and MinGW import library
gcc -shared \
	-o "$prefix/bin/libbz2.dll" \
	"${objects[@]}" \
	"$src/libbz2.def" \
	-Wl,--out-implib,"$prefix/lib/libbz2.dll.a"

# CLI utils, linked statically
gcc -O2 -DNDEBUG -D_FILE_OFFSET_BITS=64 \
	-I"$src" \
	"$src/bzip2.c" \
	"$prefix/lib/libbz2.a" \
	-o "$prefix/bin/bzip2.exe"

gcc -O2 -DNDEBUG -D_FILE_OFFSET_BITS=64 \
	"$src/bzip2recover.c" \
	-o "$prefix/bin/bzip2recover.exe"

cp "$src/bzlib.h" "$prefix/include/"
cp "$src/LICENSE" "$prefix/"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
