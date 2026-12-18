#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/ogg"

bash "$root/scripts/build-cmake-both.sh" libogg "$src" \
	-DINSTALL_DOCS=OFF

bash "$root/scripts/install-license.sh" "$src" "$prefix"
