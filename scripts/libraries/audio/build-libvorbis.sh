#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/vorbis"
ogg_prefix="$root/build/dependencies/install/libogg"
patch_file="$root/patches/libvorbis/0001-use-def-files-only-with-msvc.patch"

if patch --dry-run --silent --reverse -p1 -d "$src" -i "$patch_file"; then
	echo "libvorbis patch already applied."
else
	patch --batch --forward -p1 -d "$src" -i "$patch_file"
fi

bash "$root/scripts/build-cmake-both.sh" libvorbis "$src" \
	-DCMAKE_PREFIX_PATH="$ogg_prefix" \
	-DBUILD_TESTING=OFF
