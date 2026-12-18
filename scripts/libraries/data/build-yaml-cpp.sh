#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/yaml-cpp"
patch_file="$root/patches/yaml-cpp/0001-fix-missing-cstdint-include.patch"

if patch --dry-run --silent --reverse -p1 -d "$src" -i "$patch_file"; then
	echo "yaml-cpp compatibility patch already applied."
else
	patch --batch --forward -p1 -d "$src" -i "$patch_file"
fi

bash "$root/scripts/build-cmake-both.sh" yaml-cpp "$src" \
	-DYAML_CPP_BUILD_TESTS=OFF \
	-DYAML_CPP_BUILD_TOOLS=OFF \
	-DYAML_BUILD_SHARED_LIBS=ON
