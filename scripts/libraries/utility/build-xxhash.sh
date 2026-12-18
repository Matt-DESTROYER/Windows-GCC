#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/xxhash"

LICENSE_DIR="$src" bash "$root/scripts/build-cmake-both.sh" xxhash "$src/build/cmake" \
	-DXXHASH_BUILD_XXHSUM=ON \
	-DDISPATCH=ON
