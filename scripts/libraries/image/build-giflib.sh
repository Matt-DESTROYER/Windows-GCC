#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

src="$root/work/sources/giflib-6.1.3"
prefix="$root/build/dependencies/install/giflib"

cd "$src"
make -j"$(( $(nproc) / 2 > 0 ? $(nproc) / 2 : 1 ))" libgif.a libutil.a

# shared: libgif first, then libutil linked against it.
cc -shared -o libgif-7.dll -Wl,--out-implib,libgif.dll.a \
	dgif_lib.o egif_lib.o gifalloc.o gif_err.o gif_font.o gif_hash.o \
	openbsd-reallocarray.o quantize.o -lm
cc -shared -o libutil-7.dll -Wl,--out-implib,libutil.dll.a \
	qprintf.o getarg.o -L. -lgif

mkdir -p "$prefix/lib" "$prefix/bin" "$prefix/include"
install -m 644 libgif.a libutil.a libgif.dll.a libutil.dll.a "$prefix/lib/"
install -m 755 libgif-7.dll libutil-7.dll "$prefix/bin/"
install -m 644 gif_lib.h "$prefix/include/"

license=""
for candidate in COPYING LICENSE; do
	if [ -f "$src/$candidate" ]; then
		license="$src/$candidate"
		break
	fi
done

if [ -z "$license" ]; then
	echo "giflib: no COPYING or LICENSE file found in $src" >&2
	exit 1
fi

install -m 644 "$license" "$prefix/LICENSE"
