#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/work/sources/icu/icu4c/source"
build="$root/build/dependencies/icu"
prefix="$root/build/dependencies/install/icu"

patch_file="$root/patches/icu/0001-fix-feature-test-macro-values.patch"

if patch --dry-run --silent --reverse -p1 -d "$root/work/sources/icu" -i "$patch_file"; then
	echo "ICU compatibility patch already applied."
else
	patch --batch --forward -p1 -d "$root/work/sources/icu" -i "$patch_file"
fi

mkdir -p "$build"
rm -rf "$prefix"
mkdir -p "$prefix"
cd "$build"

# ICU's MinGW configuration is supplied by the upstream runConfigureICU wrapper.
"$src/runConfigureICU" MinGW --prefix="$prefix" --enable-static --disable-shared \
	--disable-tests --disable-samples --disable-extras

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install
