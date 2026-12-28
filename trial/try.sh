#!/bin/bash
# Try one Luanti, the client or the server, in a folder of its own: does it start, do its tests pass (the map and the mod
# storage in PostgreSQL too), and can it download over https? The checks run it, for Linux inside a container:
#
#   trial/try.sh <program>
#
# POSTGRES says how to reach a PostgreSQL with an empty database named as the program.
set -uo pipefail
luanti=$1
repo=$(cd "$(dirname "$0")/.." && pwd)
name=${luanti##*/}
cd "$(mktemp -d)" && export HOME=$PWD
export MINETEST_POSTGRESQL_CONNECT_STRING="$POSTGRES dbname=$name"
[ "$name" = luantiserver ] && host=() || host=(--server) # the server knows no --server
. "$repo/trial/versions.sh"
if [ -e /etc/os-release ]; then . /etc/os-release; else PRETTY_NAME="macOS $(sw_vers -productVersion) $(uname -m)"; fi
fail() { echo "FAILED $PRETTY_NAME, $name: $1"; tail -5 "${2:-/dev/null}"; exit 1; }
[[ "$("$luanti" --version | head -1)" == "Luanti $LUANTI_VERSION ("* ]] || fail "doesn't start"
timeout 120 "$luanti" --run-unittests > tests.log 2>&1 || { grep -A3 'assertion failed' tests.log; fail "unit tests" tests.log; }
grep -q -- '-------- PostgreSQL$' tests.log || fail "PostgreSQL wasn't tested"
mkdir -p world/worldmods/netcheck && cp "$repo/trial/netcheck.lua" world/worldmods/netcheck/init.lua
echo 'name = netcheck' > world/worldmods/netcheck/mod.conf
echo 'secure.http_mods = netcheck' > luanti.conf
LUANTI_GAME_PATH=$repo/$SOURCE/games timeout 60 "$luanti" "${host[@]}" --world world --gameid devtest --config luanti.conf > server.log 2>&1
grep -q 'HTTPS ok' server.log || { grep HTTPFetch server.log; fail "https" server.log; }
echo "ok $PRETTY_NAME, $name: $(grep -oE '[0-9]+ / [0-9]+ failed individual tests' tests.log), https works"
