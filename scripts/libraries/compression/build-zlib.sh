#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/zlib"
prefix="$root/build/dependencies/install/zlib"

make -C "$src" -f win32/Makefile.gcc \
	-j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))" \
	SHARED_MODE=1

make -C "$src" -f win32/Makefile.gcc \
	install \
	SHARED_MODE=1 \
	INCLUDE_PATH="$prefix/include" \
	LIBRARY_PATH="$prefix/lib" \
	BINARY_PATH="$prefix/bin"
