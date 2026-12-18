#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/uthash"
prefix="$root/build/dependencies/install/uthash"

mkdir -p "$prefix/include"

cp "$src"/src/*.h "$prefix/include/"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
