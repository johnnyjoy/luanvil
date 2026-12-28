#!/usr/bin/env bash
# Try dist/'s Mac zip on this Mac, with a PostgreSQL of its own, built here from its source: on Intel
# Homebrew would compile for most of an hour. Needs from Homebrew: bash flock bison. No window is opened.
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
postgres=$PWD/work/postgresql-$POSTGRESQL_VERSION
export PATH=$postgres/bin:$(brew --prefix bison)/bin:$PATH
timeout() { perl -e 'alarm shift; exec @ARGV' "$@"; } && export -f timeout # the Mac has none
zip=dist/luanti_${RELEASE}_macos_$(uname -m).zip
checked=$PWD/work/check-mac
port=55433

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
if [ ! -x "$postgres/bin/postgres" ]; then
	rm -rf "$postgres.build" && mkdir -p "$postgres.build" && (
		cd "$postgres.build" &&
		curl -sSfL -o source.tar.bz2 "https://ftp.postgresql.org/pub/source/v$POSTGRESQL_VERSION/postgresql-$POSTGRESQL_VERSION.tar.bz2" &&
		echo "$POSTGRESQL_SHA256  source.tar.bz2" | shasum -a 256 -c &&
		tar xf source.tar.bz2 --strip-components 1 &&
		./configure --prefix="$postgres" --without-icu --without-readline --without-zlib &&
		make -j"$(sysctl -n hw.logicalcpu)" install
	) > "$postgres.log" 2>&1 || { tail -30 "$postgres.log"; exit 1; }
fi
rm -rf "$checked" && mkdir -p "$checked" && unzip -q "$zip" -d "$checked" || exit 1
[ -z "$(find "$checked" -type l)" ] || { echo "FAILED: the zip holds links"; exit 1; }
sha256sum "$zip"
app=$checked/luanti.app
codesign --verify --deep --strict "$app" || { echo "FAILED: its signature is broken"; exit 1; }
echo "for macOS $(otool -l "$app/Contents/MacOS/luanti" | awk '/minos/ { print $2; exit }') and newer, $(lipo -archs "$app/Contents/MacOS/luanti")"
database=$(mktemp -d)
initdb -D "$database" -U minetest -A trust > "$checked/postgres.log" 2>&1 || { tail "$checked/postgres.log"; exit 1; }
pg_ctl -D "$database" -o "-p $port -k $database" -l "$checked/postgres.log" -w start > /dev/null || { tail "$checked/postgres.log"; exit 1; }
trap 'pg_ctl -D "$database" -m immediate stop > /dev/null' EXIT
createdb -h 127.0.0.1 -p $port -U minetest luanti || exit 1
POSTGRES="host=127.0.0.1 port=$port user=minetest" bash trial/try.sh "$app/Contents/MacOS/luanti"
