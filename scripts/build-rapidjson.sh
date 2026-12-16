#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/work/sources/rapidjson"
prefix="$root/build/dependencies/install/rapidjson"

rm -rf "$prefix"
mkdir -p "$prefix/include"
cp -a "$src/include/rapidjson" "$prefix/include/"
cp "$src/license.txt" "$prefix/" 2>/dev/null || cp "$src/license" "$prefix/" 2>/dev/null || true

echo "RapidJSON headers installed successfully."
