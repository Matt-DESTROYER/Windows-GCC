#!/bin/bash
set -euo pipefail

root="$PWD"

src="$root/work/sources/openssl-3.5.10"
build="$root/build/openssl"
prefix="$root/build/dependencies/install/openssl"

mkdir -p "$build"
cd "$build"

rm -rf "$prefix"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

perl "$src/Configure" mingw64 \
    shared \
    --prefix="$prefix" \
    --libdir=lib \
    --openssldir="$prefix/ssl"

make -j"$jobs"
make install_sw

bash "$root/scripts/install-license.sh" "$src" "$prefix"
