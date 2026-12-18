#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/xz"

bash "$root/scripts/build-cmake-both.sh" xz "$src" \
	-DXZ_NLS=OFF \
	-DXZ_DOXYGEN=OFF
