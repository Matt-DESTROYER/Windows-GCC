#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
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

mkdir -p "$build/lib" "$build/stubdata"

# build the libraries first
make -j"$jobs" -C "$build/stubdata"
make -j"$jobs" -C "$build/common"
make -j"$jobs" -C "$build/i18n"
make -j"$jobs" -C "$build/io"
make -j"$jobs" -C "$build/tools/toolutil"

# the tools link with unprefixed names, so provide them for every
# static library ICU built
for lib in "$build"/lib/libsicu*.a; do
	cp "$lib" "${lib/libsicu/libicu}"
done

cp "$build/stubdata/libsicudt.a" "$build/stubdata/libicudt.a"

make -j"$jobs"
make install

bash "$root/scripts/install-license.sh" "$root/work/sources/icu" "$prefix"
