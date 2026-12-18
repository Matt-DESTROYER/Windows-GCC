#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/pugixml"

bash "$root/scripts/build-cmake-both.sh" pugixml "$src" \
	-DBUILD_TESTS=OFF \
	-DBUILD_SHARED_AND_STATIC_LIBS=ON
