#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/libcsv-3.0.3"
build="$root/build/dependencies/libcsv"
prefix="$root/build/dependencies/install/libcsv"

rm -rf "$build" "$prefix"
mkdir -p "$build" "$prefix"
cd "$build"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

"$src/configure" \
    --prefix="$prefix" \
    --enable-shared \
    --enable-static

make -o aclocal.m4 -j"$jobs"
make install

bash "$root/scripts/install-license.sh" "$src" "$prefix"
