#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

bash scripts/build-gmp.sh
bash scripts/build-mpfr.sh
bash scripts/build-mpc.sh
bash scripts/build-isl.sh

prefix="$root/build/dependencies/install"

# verify each static library
for library in gmp mpfr mpc isl; do
	if [[ ! -f "$root/build/dependencies/install/$library/lib/lib$library.a" ]]; then
		echo "Missing dependency library: lib$library.a"
		exit 1
	fi
done

echo "All GCC dependencies built successfully."
