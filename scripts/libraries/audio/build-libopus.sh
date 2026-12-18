#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/opus"

bash "$root/scripts/build-cmake-both.sh" libopus "$src" \
	-DOPUS_BUILD_SHARED_LIBRARY=ON \
	-DOPUS_BUILD_TESTING=OFF \
	-DOPUS_BUILD_PROGRAMS=OFF

bash "$root/scripts/install-license.sh" "$src" "$prefix"
