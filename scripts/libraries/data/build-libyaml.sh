#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/libyaml"

bash "$root/scripts/build-cmake-both.sh" libyaml "$src" \
	-DYAML_BUILD_SHARED_LIBS=ON \
	-DYAML_BUILD_TESTS=OFF
