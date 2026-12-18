#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
src="$root/work/sources/sqlite"
build="$root/build/dependencies/sqlite"
prefix="$root/build/dependencies/install/sqlite"

mkdir -p "$build" "$prefix/include" "$prefix/lib" "$prefix/bin"
jobs="$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"

# The SQLite Fossil/Git source tree is not guaranteed to contain the generated amalgamation.
# Generate it using the project's Tcl-based make target before compiling.
command -v tclsh >/dev/null || {
	echo "tclsh is required to generate the SQLite amalgamation." >&2
	exit 1
}

cd "$build"
"$src/configure"
make -j"$jobs" sqlite3.c

test -f "$build/sqlite3.c"
test -f "$build/sqlite3.h"

gcc -O2 -DNDEBUG -DSQLITE_THREADSAFE=1 -DSQLITE_ENABLE_FTS5 \
	-DSQLITE_ENABLE_JSON1 -DSQLITE_ENABLE_RTREE \
	-c "$build/sqlite3.c" -o "$build/sqlite3.o"
ar rcs "$prefix/lib/libsqlite3.a" "$build/sqlite3.o"

gcc -O2 -DNDEBUG -DSQLITE_THREADSAFE=1 -DSQLITE_ENABLE_FTS5 \
	-DSQLITE_ENABLE_JSON1 -DSQLITE_ENABLE_RTREE \
	-shared -Wl,--out-implib,"$prefix/lib/libsqlite3.dll.a" \
	-o "$prefix/bin/sqlite3.dll" "$build/sqlite3.c" \
	-lws2_32 -lcrypt32 -lbcrypt
cp "$build/sqlite3.h" "$prefix/include/"

bash "$root/scripts/install-license.sh" "$src" "$prefix" \
	"$root/licenses/sqlite-public-domain.txt"
