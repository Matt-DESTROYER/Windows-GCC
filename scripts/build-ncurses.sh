#!/bin/bash
set -euo pipefail

target=x86_64-w64-mingw32
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

src="$root/work/sources/ncurses-6.6"
build="$root/build/dependencies/ncurses"
prefix="$root/build/dependencies/install/ncurses"

rm -rf "$build"
mkdir -p "$build"
cd "$build"

patch_file="$root/patches/ncurses/0001-fix-mingw-widechar-handling.patch"

if patch --dry-run --silent --reverse -p1 -d "$src" -i "$patch_file"; then
    echo "ncurses UCRT compatibility patch already applied."
else
    patch --batch --forward -p1 -d "$src" -i "$patch_file"
fi

"$src/configure" \
	--build="$target" \
	--host="$target" \
	--prefix="$prefix" \
	--enable-widec \
	--with-normal \
	--without-shared \
	--without-debug \
	--without-ada \
	--without-cxx \
	--without-cxx-binding \
	--without-progs \
	--without-manpages \
	--without-tests \
	--without-tack \
	--disable-db-install

make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))"
make install

if [[ ! -f "$prefix/lib/libncursesw.a" ]]; then
	echo "Missing static ncurses library: $prefix/lib/libncursesw.a" >&2
	exit 1
fi

echo "ncurses installed successfully."
find "$prefix" -type f
