#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/openssl-3.5.10"
build="$root/build/openssl"
prefix="$root/build/dependencies/install/openssl"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

rm -rf "$build" "$prefix"

mkdir -p "$build" "$prefix"

# ---------------------------------------------------------------------------
# Static build
# ---------------------------------------------------------------------------

echo "=== Building static OpenSSL ==="

static_src="$build/static"

mkdir -p "$static_src"
cp -a "$src/." "$static_src/"

cd "$static_src"

perl Configure mingw64 \
    --prefix="$prefix" \
    --libdir=lib \
    --openssldir="$prefix/ssl" \
    no-shared

make -j"$jobs"
make install_sw

# ---------------------------------------------------------------------------
# Shared build
# ---------------------------------------------------------------------------

echo "=== Building shared OpenSSL ==="

shared_src="$build/shared"

mkdir -p "$shared_src"
cp -a "$src/." "$shared_src/"

cd "$shared_src"

perl Configure mingw64 \
    --prefix="$prefix" \
    --libdir=lib \
    --openssldir="$prefix/ssl"

make -j"$jobs"
make install_sw

echo "=== OpenSSL installation complete ==="

