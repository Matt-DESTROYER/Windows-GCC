#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/vorbis"
build="$root/build/libvorbis"
prefix="$root/build/dependencies/install/libvorbis"
ogg_prefix="$root/build/dependencies/install/libogg"

patch_file="$root/patches/libvorbis/0001-use-def-files-only-with-msvc.patch"
if patch --dry-run --silent --reverse -p1 -d "$src" -i "$patch_file"; then
	echo "libvorbis patch already applied."
else
	patch --batch --forward -p1 -d "$src" -i "$patch_file"
fi

cmake -S "$src" -B "$build" \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_PREFIX_PATH="$ogg_prefix" \
	-DBUILD_SHARED_LIBS=ON \
	-DBUILD_TESTING=OFF

cmake --build "$build" --parallel
cmake --install "$build"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
