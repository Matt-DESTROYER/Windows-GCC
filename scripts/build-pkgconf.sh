#!/bin/bash
set -euo pipefail

# DEBUG
echo "Python: $(command -v python3)"
python3 --version
echo "pkgconf: $(command -v pkgconf)"
echo "PKG_CONFIG_PATH: ${PKG_CONFIG_PATH:-<unset>}"

root="$PWD"

prefix="$root/dist"
stage="$root/build/stage/pkgconf"
install="$root/build/install/pkgconf"

src="$root/work/sources/pkgconf"
build="$root/build/pkgconf"

mkdir -p "$build"
cd "$build"

rm -rf "$stage" "$install"

# use our built ninja
export PATH="$root/build/install/ninja/bin:$PATH"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

meson setup "$build" "$src" \
	--prefix="$prefix" \
	--buildtype=release \
	--default-library=static

ninja -j"$jobs" -C "$build"

DESTDIR="$stage" ninja -C "$build" install

mkdir -p "$install"
cp -a "$stage$prefix/." "$install/"

# Provide the conventional pkg-config executable name.
cp "$install/bin/pkgconf.exe" "$install/bin/pkg-config.exe"
