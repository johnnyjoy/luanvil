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
	exec docker run --init --name "luanvil-windows-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "$WINDOWS_IMAGE" bash /repo/trial/windows.sh inside
fi

work=$PWD/work/windows-$LUANTI_VERSION
source=$PWD/$SOURCE
toolchain=$work/toolchain
libpq=$work/libpq-$POSTGRESQL_VERSION
trap 'chown -R "$OWNER" "$work" "$source" /repo/dist' EXIT
mkdir -p "$work"
export DEBIAN_FRONTEND=noninteractive
apt-get -qq update
apt-get -qq install -y --no-install-recommends bison flex perl make gcc libc6-dev gettext cmake zip unzip wget ca-certificates bzip2 xz-utils > /dev/null

# Luanti's own compiler for Windows, checked against its own list.
if [ ! -d "$toolchain" ]; then
	rm -rf "$toolchain.coming" && mkdir "$toolchain.coming"
	(cd "$work" && bash "$source/util/buildbot/download_toolchain.sh" "$toolchain.coming" > toolchain.log 2>&1) || { tail -5 "$work/toolchain.log"; exit 1; }
	mv "$toolchain.coming" "$toolchain"
fi
export PATH=$toolchain/bin:$PATH

# libpq alone, without encryption: enough for a database on this computer or a trusted network.
if [ ! -d "$libpq" ]; then
	cd "$work" && rm -rf postgresql "$libpq.coming"
	wget -q -O postgresql.tar.bz2 "https://ftp.postgresql.org/pub/source/v$POSTGRESQL_VERSION/postgresql-$POSTGRESQL_VERSION.tar.bz2"
	echo "$POSTGRESQL_SHA256  postgresql.tar.bz2" | sha256sum -c
	mkdir postgresql && tar xf postgresql.tar.bz2 -C postgresql --strip-components=1
	cd postgresql
	# Clang refuses a pointer type in pg_get_line.c, which libpq never calls: a warning is enough.
	./configure --host=x86_64-w64-mingw32 CC=x86_64-w64-mingw32-clang CFLAGS="-O2 -Wno-error=incompatible-pointer-types" \
		--prefix="$libpq.coming" --without-readline --without-icu --without-zlib > configure.log 2>&1 || { tail -20 configure.log; exit 1; }
	for part in src/include src/common src/port src/interfaces/libpq; do make -j"$(nproc)" -C $part > make.log 2>&1 || { tail -30 make.log; exit 1; }; done
	make -C src/include install > /dev/null
	make -C src/interfaces/libpq install > /dev/null
	cp COPYRIGHT "$libpq.coming/" && mv "$libpq.coming" "$libpq" # last, so that a broken off build isn't taken for a whole one
fi

# On Windows PostgreSQL calls the library to link with libpq.a; the code itself is in libpq.dll.
# EXTRA_DLL replaces the script's own list, so the compiler's three have to be named again.
runtime=$toolchain/x86_64-w64-mingw32/bin
EXISTING_MINETEST_DIR=$source bash "$source/util/buildbot/buildwin64.sh" "$work/build" \
	-DREQUIRE_LUAJIT=TRUE -DENABLE_LEVELDB=OFF -DLEVELDB_DLL= -DENABLE_UPDATE_CHECKER=FALSE \
	-DPostgreSQL_INCLUDE_DIR="$libpq/include" -DPostgreSQL_TYPE_INCLUDE_DIR="$libpq/include" -DPostgreSQL_LIBRARY="$libpq/lib/libpq.a" \
	"-DEXTRA_DLL=$runtime/libc++.dll;$runtime/libunwind.dll;$runtime/libwinpthread-1.dll;$libpq/bin/libpq.dll" > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }
grep -q 'PostgreSQL backend enabled' "$work/build.log" || { echo "Built without PostgreSQL: see $work/build.log"; exit 1; }
if unzip -l "$work/build/build/luanti-$LUANTI_VERSION-win64.zip" | grep -i leveldb; then echo "LevelDB is in the zip"; exit 1; fi

# Luanti's ready-made libraries come without their licences: licences-windows/ has them, named as the libraries'
# own zips, version and all. After a new version its licence is missing here, and the build stops.
name=luanti-$LUANTI_VERSION-win64
licences=$work/$name/licences
rm -rf "$work/$name" && bash /repo/trial/licences.sh "$licences"
for library in "$work"/build/libs/*-win64.zip; do
	library=$(basename "$library" -win64.zip)
	[[ $library == libleveldb-* ]] || cp "/repo/trial/licences-windows/$library.txt" "$licences/" # fetched, not used
done
cp /repo/trial/licences-windows/mini-gmp.txt "$licences/"
sed -n '/^\/\/ Beginning of content of file: LICENSE/,/^\/\/ End of content of file: LICENSE/p' "$source/lib/jsoncpp/jsoncpp.cpp" > "$licences/jsoncpp.txt"
cp "$libpq/COPYRIGHT" "$licences/libpq-$POSTGRESQL_VERSION.txt"
cp "$toolchain/LICENSE.TXT" "$licences/libc++-libunwind.txt"
cp "$toolchain"/x86_64-w64-mingw32/share/mingw32/COPYING.{MinGW-w64-runtime,winpthreads}.txt "$licences/"
rm -f "/repo/dist/luanti-$RELEASE-win64.zip" && cp "$work/build/build/$name.zip" "/repo/dist/luanti-$RELEASE-win64.zip"
cd "$work" && zip -q -r "/repo/dist/luanti-$RELEASE-win64.zip" "$name"
echo "made dist/luanti-$RELEASE-win64.zip"
