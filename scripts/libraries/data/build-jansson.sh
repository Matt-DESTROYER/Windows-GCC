#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/jansson"

bash "$root/scripts/build-cmake-both.sh" jansson "$src" \
	-DJANSSON_BUILD_DOCS=OFF \
	-DJANSSON_WITHOUT_TESTS=ON \
	-DJANSSON_EXAMPLES=OFF
