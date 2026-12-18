#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/glfw"

bash "$root/scripts/build-cmake-both.sh" glfw "$src" \
	-DGLFW_BUILD_EXAMPLES=OFF \
	-DGLFW_BUILD_TESTS=OFF \
	-DGLFW_BUILD_DOCS=OFF \
	-DGLFW_BUILD_WAYLAND=OFF

bash "$root/scripts/install-license.sh" "$src" "$prefix"
