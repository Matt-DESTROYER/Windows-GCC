#!/bin/bash
set -euo pipefail

root="$PWD"

stage="$root/build/stage/cmake"
prefix="$stage/usr/local"
install="$root/build/install/cmake"

src="$root/work/sources/cmake-4.5.1"
build="$root/build/cmake"

openssl_prefix="$root/build/dependencies/install/openssl"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

LDFLAGS="-static" \
"$src/bootstrap" \
    --prefix="$prefix" \
    --parallel="$jobs" \
    -- \
    -DCMAKE_USE_OPENSSL=ON \
    -DOPENSSL_ROOT_DIR="$openssl_prefix" \
    -DOPENSSL_USE_STATIC_LIBS=TRUE

make -j"$jobs"
make install

mkdir -p "$install"
cp -a "$prefix/." "$install/"
