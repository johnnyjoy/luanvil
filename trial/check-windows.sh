#!/bin/bash
# Run dist/'s Windows zip: does it start, do its tests pass (the map and the mod storage in PostgreSQL
# too), and can it download over https? On Linux it needs Docker and Wine; on Windows, Git's bash and a
# PostgreSQL whose programs are in $PGBIN, as on GitHub's machines. No window is opened.
# What it said is kept in work/check-windows/.
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
unset DISPLAY WAYLAND_DISPLAY
export WINEPREFIX=$PWD/work/wine WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml="
checked=$PWD/work/check-windows
if [ "$(uname -o)" = Msys ]; then
	system="$(powershell -NoProfile -Command '(Get-CimInstance Win32_OperatingSystem).Caption' | tr -d '\r')"
	postgres=$(cygpath -u "$PGBIN")
	run=(env "PATH=$(cygpath -S)") # only Windows' own DLLs: one missing from the zip must show
	flock() { :; } && export -f flock # source.sh's; Git's bash has none, and nothing else runs here
	unzip() { "$(cygpath -S)/tar" -xf "$2" -C "$4"; } # Git's bash has none; Windows' tar opens zips
else
	system="Windows (Wine)"
	run=(wine)
fi
fail() { echo "FAILED $system: $1"; tail -5 "${2:-/dev/null}"; exit 1; }

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
rm -rf "$checked" && mkdir -p "$checked" "$WINEPREFIX" && unzip -q "dist/luanti-$RELEASE-win64.zip" -d "$checked" || exit 1
sha256sum "dist/luanti-$RELEASE-win64.zip"
if [ -n "${postgres:-}" ]; then
	port=55433
	cd "$checked" && "$postgres/initdb" -D database -U minetest -A trust > postgres.log 2>&1 || fail "initdb" postgres.log
	trap '"$postgres/pg_ctl" -D "$checked/database" -m immediate stop > /dev/null' EXIT
	"$postgres/pg_ctl" -D database -o "-p $port" -l postgres.log -w start > pg_ctl.log 2>&1 || fail "PostgreSQL doesn't start" postgres.log
	"$postgres/createdb" -h 127.0.0.1 -p $port -U minetest minetest || exit 1
	cd "$OLDPWD"
else
	database=luanvil-check-windows-$$
	trap 'docker rm -fv "$database" > /dev/null' EXIT
	docker run -d --name "$database" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest -p 127.0.0.1::5432 "$POSTGRES_IMAGE" > /dev/null || exit 1
	timeout 60 bash -c "until docker exec $database pg_isready -h 127.0.0.1 -q; do sleep 1; done" || fail "PostgreSQL doesn't start"
	port=$(docker port "$database" 5432 | cut -d: -f2)
fi

cd "$checked/luanti-$LUANTI_VERSION-win64" || exit 1
[ "$(timeout 120 "${run[@]}" bin/luanti.exe --version 2> /dev/null | head -1 | tr -d '\r')" = "Luanti $LUANTI_VERSION (Windows)" ] || fail "doesn't start"
MINETEST_POSTGRESQL_CONNECT_STRING="host=127.0.0.1 port=$port user=minetest password=minetest dbname=minetest" \
	timeout 120 "${run[@]}" bin/luanti.exe --run-unittests 2>&1 | tr -d '\r' > ../tests.log
grep -q -- '-------- PostgreSQL$' ../tests.log || fail "PostgreSQL wasn't tested" ../tests.log
# The official zip fails this one too (docs/luanti-facts.md).
[ "$(grep '^\[FAIL\]' ../tests.log | sed 's/ - .*//')" = "[FAIL] testLuaDestructors" ] && grep -q 'Unit Test Results' ../tests.log || fail "unit tests" ../tests.log
mkdir -p games && cp -r "$OLDPWD/$SOURCE/games/devtest" games/
mkdir -p worlds/check/worldmods/netcheck && cp "$OLDPWD/trial/netcheck.lua" worlds/check/worldmods/netcheck/init.lua
echo 'name = netcheck' > worlds/check/worldmods/netcheck/mod.conf
echo 'secure.http_mods = netcheck' > check.conf
timeout 60 "${run[@]}" bin/luanti.exe --server --world worlds/check --gameid devtest --config check.conf --port 30987 2>&1 | tr -d '\r' > ../server.log
grep -q 'HTTPS ok' ../server.log || fail "https" ../server.log
echo "ok $system: $(grep -oE '[0-9]+ / [0-9]+ failed individual tests' ../tests.log), https works"
