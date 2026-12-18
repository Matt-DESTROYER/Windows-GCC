#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/libxml2"

bash "$root/scripts/build-cmake-both.sh" libxml2 "$src" \
	-DLIBXML2_WITH_PYTHON=OFF \
	-DLIBXML2_WITH_LZMA=OFF \
	-DLIBXML2_WITH_ICU=OFF \
	-DLIBXML2_WITH_ZLIB=OFF \
	-DLIBXML2_WITH_ICONV=OFF \
	-DLIBXML2_WITH_HTTP=OFF \
	-DLIBXML2_WITH_TESTS=OFF \
	-DLIBXML2_WITH_PROGRAMS=OFF
