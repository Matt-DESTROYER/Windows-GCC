#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/cJSON"

bash "$root/scripts/build-cmake-both.sh" cJSON "$src" \
	-DBUILD_SHARED_AND_STATIC_LIBS=ON \
	-DENABLE_CJSON_TEST=OFF
