#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/miniaudio"
prefix="$root/build/dependencies/install/miniaudio"

mkdir -p "$prefix/include"
cp "$src/miniaudio.h" "$prefix/include/miniaudio.h"

bash "$root/scripts/install-license.sh" "$src" "$prefix"
