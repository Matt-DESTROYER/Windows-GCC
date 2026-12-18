#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/simdjson"
build="$root/build/dependencies/simdjson"
prefix="$root/build/dependencies/install/simdjson"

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
		-DSIMDJSON_DEVELOPER_MODE=OFF -DSIMDJSON_BUILD_STATIC=ON -DSIMDJSON_BUILD_SHARED=ON -DSIMDJSON_BUILD_TESTS=OFF -DSIMDJSON_BUILD_EXAMPLES=OFF

	cmake --build "$build/$kind" --parallel "$jobs"
	cmake --install "$build/$kind"
done

bash "$root/scripts/install-license.sh" "$src" "$prefix"
