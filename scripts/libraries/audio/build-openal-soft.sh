#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/openal-soft"

bash "$root/scripts/build-cmake-both.sh" openal-soft "$src" \
	-DALSOFT_ENABLE_MODULES=OFF \
	-DCMAKE_CXX_SCAN_FOR_MODULES=OFF \
	-DALSOFT_EXAMPLES=OFF \
	-DALSOFT_UTILS=OFF \
	-DALSOFT_TESTS=OFF

bash "$root/scripts/install-license.sh" "$src" "$prefix"
