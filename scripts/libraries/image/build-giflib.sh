#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/giflib-6.1.3"
prefix="$root/build/dependencies/install/giflib"

make -C "$src" -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

make -C "$src" install \
	PREFIX="$prefix" \
	INSTALL="install"
