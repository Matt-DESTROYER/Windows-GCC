#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/gmp-6.3.0"
build="$root/build/dependencies/gmp"
prefix="$root/build/dependencies/install/gmp"

mkdir -p "$build"
cd "$build"

echo "[TEMP] Compiler diagnostics"
gcc --version
gcc -dumpmachine

echo 'int main(void) { return 0; }' |
	gcc -x c - -o compiler-test.exe

./compiler-test.exe
echo "Compiler test passed."

echo "Checking GMP source directory:"
ls -la "$src"

if [[ ! -f "$src/gmp-h.in" ]]; then
    echo "ERROR: GMP source is missing gmp-h.in"
    exit 1
fi

if ! CC=gcc CFLAGS="-std=gnu17" \
		../../../work/sources/gmp-6.3.0/configure \
	--build="$target" \
	--prefix="$prefix" \
	--enable-static \
	--disable-shared; then
	echo "GMP configure failed. Showing config.log:"
	grep -n -B 15 -A 35 -E \
		"long long reliability|conftest|error:|undefined reference|cannot find" \
			config.log | tail -n 250
	exit 1
fi

make -j"${JOBS:-2}"
make install
