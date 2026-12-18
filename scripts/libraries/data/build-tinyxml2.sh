#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/tinyxml2"

bash "$root/scripts/build-cmake-both.sh" tinyxml2 "$src" \
	-DBUILD_TESTING=OFF \
	-Dtinyxml2_BUILD_TESTING=OFF
