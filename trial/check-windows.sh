#!/bin/bash
# Run dist/'s Windows zip under Wine: does it start, and do its tests pass (the map in PostgreSQL
# too)? Needs Docker and Wine. No window is opened.
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
unset DISPLAY WAYLAND_DISPLAY
export WINEPREFIX=$PWD/work/wine WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml="
rm -rf work/check-windows && mkdir -p work/check-windows "$WINEPREFIX" && unzip -q "dist/luanti-$LUANTI_VERSION-win64.zip" -d work/check-windows || exit 1

database=luanvil-check-windows-$$
docker run -d --name "$database" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest -p 127.0.0.1::5432 postgres:17-alpine > /dev/null
trap 'docker rm -f "$database" > /dev/null' EXIT
until docker exec "$database" pg_isready -h 127.0.0.1 -q; do sleep 1; done
port=$(docker port "$database" 5432 | cut -d: -f2)

cd "work/check-windows/luanti-$LUANTI_VERSION-win64"
[ "$(wine bin/luanti.exe --version 2> /dev/null | head -1 | tr -d '\r')" = "Luanti $LUANTI_VERSION (Windows)" ] || { echo "FAILED: doesn't start"; exit 1; }
MINETEST_POSTGRESQL_CONNECT_STRING="host=127.0.0.1 port=$port user=minetest password=minetest dbname=minetest" wine bin/luanti.exe --run-unittests > ../tests.log 2>&1
grep -q -- '-------- PostgreSQL' <(grep -v 'database (' ../tests.log) || { echo "FAILED: PostgreSQL wasn't tested"; exit 1; }
# The official zip fails this one too (docs/luanti-facts.md).
failed=$(grep '^\[FAIL\]' ../tests.log | tr -d '\r' | sed 's/ - .*//')
[ "$failed" = "[FAIL] testLuaDestructors" ] && grep -q 'Unit Test Results' ../tests.log || { echo "FAILED: $failed"; tail -5 ../tests.log; exit 1; }
echo "ok Windows (Wine)"
