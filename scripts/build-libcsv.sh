#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/work/sources/libcsv"
build="$root/build/dependencies/libcsv"
prefix="$root/build/dependencies/install/libcsv"

rm -rf "$build" "$prefix"
mkdir -p "$build" "$prefix"
cd "$build"

cd "$src"
./configure --prefix="$prefix" --enable-shared --enable-static
make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

echo "libcsv installed successfully."
