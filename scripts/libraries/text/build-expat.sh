#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/expat/expat"

bash "$root/scripts/build-cmake-both.sh" expat "$src" \
	-DEXPAT_BUILD_TESTS=OFF \
	-DEXPAT_BUILD_TOOLS=OFF \
	-DEXPAT_BUILD_EXAMPLES=OFF \
	-DEXPAT_SHARED_LIBS=ON
