#!/usr/bin/env bash
# Try dist/'s Mac zip on this Mac, with a PostgreSQL of its own. Needs from Homebrew: bash flock
# coreutils postgresql@17. No window is opened.
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
export PATH=$(brew --prefix coreutils)/libexec/gnubin:$(brew --prefix postgresql@17)/bin:$PATH
zip=dist/luanti_${RELEASE}_macos_$(uname -m).zip
checked=$PWD/work/check-mac
port=55433

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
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
