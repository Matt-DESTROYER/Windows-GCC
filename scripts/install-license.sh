#!/bin/bash
# usage: install-license.sh <source-dir> <prefix> [explicit-license-file]
set -euo pipefail

shopt -s nocaseglob

src="$1"
prefix="$2"
license="${3:-}"

if [ -z "$license" ]; then
	for candidate in LICENSE LICENSE.* LICENSE-* COPYING COPYING.* COPYRIGHT COPYRIGHT.*; do
		for file in "$src"/$candidate; do
			if [ -f "$file" ]; then
				license="$file"
				break 2
			fi
		done
	done
fi

if [ -z "$license" ]; then
	echo "error: no license file found in $src (pass one explicitly)" >&2
	exit 1
fi

mkdir -p "$prefix"
install -m 644 "$license" "$prefix/LICENSE"

echo "[license] $(basename "$license") -> $prefix/LICENSE"
