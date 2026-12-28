#!/bin/bash
# Build Luanti for Windows x64 with SQLite and PostgreSQL, from Linux: Luanti's own way of making
# its official zip, with libpq added. The result is dist/luanti-<version>-win64.zip.
#
#   trial/windows.sh          starts the container (needs Docker)
#   trial/windows.sh inside   what runs in it: /repo is this repository
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh

if [ "${1:-}" != inside ]; then
	bash trial/source.sh
	exec docker run --name "luanvil-windows-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "$WINDOWS_IMAGE" bash /repo/trial/windows.sh inside
fi

work=$PWD/work/windows
source=$PWD/work/luanti
toolchain=$work/toolchain
libpq=$work/libpq
trap 'chown -R "$OWNER" "$work" /repo/dist' EXIT
mkdir -p "$work" "$toolchain" dist
export DEBIAN_FRONTEND=noninteractive
apt-get -qq update
apt-get -qq install -y --no-install-recommends bison flex perl make gcc libc6-dev gettext cmake unzip wget ca-certificates bzip2 xz-utils > /dev/null

# Luanti's own compiler for Windows, checked against its own list.
[ -x "$toolchain/bin/clang" ] || (cd "$work" && bash "$source/util/buildbot/download_toolchain.sh" "$toolchain")
export PATH=$toolchain/bin:$PATH

# libpq alone, without encryption: enough for a database on this computer or a trusted network.
if [ ! -f "$libpq/bin/libpq.dll" ]; then
	cd "$work"
	wget -q -O postgresql.tar.bz2 "https://ftp.postgresql.org/pub/source/v$POSTGRESQL_VERSION/postgresql-$POSTGRESQL_VERSION.tar.bz2"
	echo "$POSTGRESQL_SHA256  postgresql.tar.bz2" | sha256sum -c
	mkdir -p postgresql && tar xf postgresql.tar.bz2 -C postgresql --strip-components=1
	cd postgresql
	# Clang refuses a pointer type in pg_get_line.c, which libpq never calls: a warning is enough.
	./configure --host=x86_64-w64-mingw32 CC=x86_64-w64-mingw32-clang CFLAGS="-O2 -Wno-error=incompatible-pointer-types" \
		--prefix="$libpq" --without-readline --without-icu --without-zlib > configure.log
	for part in src/include src/common src/port src/interfaces/libpq; do make -j"$(nproc)" -C $part > make.log 2>&1 || { tail -30 make.log; exit 1; }; done
	make -C src/include install > /dev/null
	make -C src/interfaces/libpq install > /dev/null
fi

# On Windows PostgreSQL calls the library to link with libpq.a; the code itself is in libpq.dll.
# EXTRA_DLL replaces the script's own list, so the compiler's three have to be named again.
runtime=$toolchain/x86_64-w64-mingw32/bin
EXISTING_MINETEST_DIR=$source bash "$source/util/buildbot/buildwin64.sh" "$work/build" \
	-DREQUIRE_LUAJIT=TRUE -DENABLE_UPDATE_CHECKER=FALSE \
	-DPostgreSQL_INCLUDE_DIR="$libpq/include" -DPostgreSQL_TYPE_INCLUDE_DIR="$libpq/include" -DPostgreSQL_LIBRARY="$libpq/lib/libpq.a" \
	"-DEXTRA_DLL=$runtime/libc++.dll;$runtime/libunwind.dll;$runtime/libwinpthread-1.dll;$libpq/bin/libpq.dll" 2>&1 | tee "$work/build.log" | grep -E '^-- .*(enabled|LuaJIT|Build)|error' || true
grep -q 'PostgreSQL backend enabled' "$work/build.log" || { echo "Built without PostgreSQL"; exit 1; }
cp "$work/build/build/luanti-$LUANTI_VERSION-win64.zip" "/repo/dist/"
