#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/work/sources/tomlplusplus"
prefix="$root/build/dependencies/install/tomlplusplus"

rm -rf "$prefix"
mkdir -p "$prefix/include"
cp -a "$src/include/toml++" "$prefix/include/"
cp "$src/LICENSE" "$prefix/" 2>/dev/null || true

echo "toml++ headers installed successfully."
