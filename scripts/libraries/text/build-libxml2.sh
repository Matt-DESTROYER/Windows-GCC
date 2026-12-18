#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/libxml2"
build="$root/build/dependencies/libxml2"
prefix="$root/build/dependencies/install/libxml2"

mkdir -p "$build"
rm -rf "$prefix"

jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

 
for kind in shared static; do
	if [[ "$kind" == "shared" ]]; then
		shared=ON
	else
		shared=OFF
	fi

	cmake -S "$src" -B "$build/$kind" -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$prefix" \
		-DCMAKE_INSTALL_BINDIR=bin \
		-DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_SHARED_LIBS="$shared" \
		-DLIBXML2_WITH_PYTHON=OFF -DLIBXML2_WITH_LZMA=OFF -DLIBXML2_WITH_ICU=OFF -DLIBXML2_WITH_ZLIB=OFF -DLIBXML2_WITH_ICONV=OFF -DLIBXML2_WITH_HTTP=OFF -DLIBXML2_WITH_TESTS=OFF -DLIBXML2_WITH_PROGRAMS=OFF

	cmake --build "$build/$kind" --parallel "$jobs"
	cmake --install "$build/$kind"
done

bash "$root/scripts/install-license.sh" "$src" "$prefix"
