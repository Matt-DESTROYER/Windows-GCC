#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/simdjson"

bash "$root/scripts/build-cmake-both.sh" simdjson "$src" \
	-DSIMDJSON_DEVELOPER_MODE=OFF \
	-DSIMDJSON_BUILD_STATIC=ON \
	-DSIMDJSON_BUILD_SHARED=ON \
	-DSIMDJSON_BUILD_TESTS=OFF \
	-DSIMDJSON_BUILD_EXAMPLES=OFF
