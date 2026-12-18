#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/expat/expat"
build="$root/build/dependencies/expat"
prefix="$root/build/dependencies/install/expat"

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
		-DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_BUILD_EXAMPLES=OFF -DEXPAT_SHARED_LIBS=ON

	cmake --build "$build/$kind" --parallel "$jobs"
	cmake --install "$build/$kind"
done

bash "$root/scripts/install-license.sh" "$src" "$prefix"
