#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/utf8proc"

bash "$root/scripts/build-cmake-both.sh" utf8proc "$src" \
	-DUTF8PROC_ENABLE_TESTING=OFF
