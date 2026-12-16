#!/bin/bash
set -euo pipefail

root="$PWD"

src="$root/work/sources/ninja"
install="$root/build/install/ninja"

rm -rf "$install"
mkdir -p "$install/bin"

cd "$src"

CXXFLAGS="-static" \
LDFLAGS="-static" \
CC=gcc CXX=g++ \
python configure.py --bootstrap --platform=mingw

cp ninja.exe "$install/bin/ninja.exe"
