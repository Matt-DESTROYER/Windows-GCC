#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/work/sources/icu/icu4c/source"
build="$root/build/dependencies/icu"
prefix="$root/build/dependencies/install/icu"

patch_file="$root/patches/icu/0001-fix-feature-test-macro-values.patch"

sed -i "s/2022'02/202202/g; s/2021'10/202110/g" \
	"$src/common/unicode/utfiterator.h"

mkdir -p "$build"
rm -rf "$prefix"
mkdir -p "$prefix"
cd "$build"

# ICU's MinGW configuration is supplied by the upstream runConfigureICU wrapper.
"$src/runConfigureICU" MinGW --prefix="$prefix" --enable-static --disable-shared \
	--disable-tests --disable-samples --disable-extras

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

make -j"$jobs" -C "$build/stubdata"
make -j"$jobs" -C "$build/common"
make -j"$jobs" -C "$build/i18n"
make -j"$jobs" -C "$build/io"
make -j"$jobs" -C "$build/tools/toolutil"

cp "$build/stubdata/libsicudt.a" "$build/stubdata/libicudt.a"
cp "$build/lib/libsicuuc.a" "$build/lib/libicuuc.a"
cp "$build/lib/libsicuin.a" "$build/lib/libicuin.a"
cp "$build/lib/libsicutu.a" "$build/lib/libicutu.a"

test -f "$build/stubdata/libicudt.a"
test -f "$build/lib/libicuuc.a"
test -f "$build/lib/libicuin.a"
test -f "$build/lib/libicutu.a"

make -j"$jobs"
make install
