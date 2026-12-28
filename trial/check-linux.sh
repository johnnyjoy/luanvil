#!/bin/bash
# Run dist/'s Linux zip on several distributions at once: does it start, do its tests pass (the map
# and the mod storage in PostgreSQL too), and can it download over https? Exits with an error when
# any of it fails. What each said is kept in work/check-linux/<number>.log.
#
#   trial/check-linux.sh          starts a PostgreSQL and a container for each distribution
#   trial/check-linux.sh inside   what runs in each: /repo is this repository
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
# Not pinned, on purpose: these stand for what players have today.
distributions=(debian:12 debian:13 ubuntu:22.04 ubuntu:26.04 fedora:latest archlinux:latest opensuse/tumbleweed almalinux:9)
checked=$PWD/work/check-linux
name=luanti-$LUANTI_VERSION-linux-x64

if [ "${1:-}" = inside ]; then
	. /etc/os-release
	fail() { echo "FAILED $PRETTY_NAME: $1"; tail -5 "${2:-/dev/null}"; exit 1; }
	here=$(mktemp -d) && cd "$here" && export HOME=$here
	# What a desktop has and a bare container lacks.
	case "$ID ${ID_LIKE:-}" in
		*debian*) apt-get -qq update && apt-get -qq install -y --no-install-recommends libgl1 ca-certificates ;;
		*suse*) zypper -q -n install Mesa-libGL1 ca-certificates-mozilla ;;
		*fedora* | *rhel*) dnf -q -y install libglvnd-glx ca-certificates ;;
		*arch*) pacman -Sy --noconfirm libglvnd ca-certificates ;;
	esac > packages.log 2>&1 || fail "its packages couldn't be installed" packages.log
	luanti=/repo/work/check-linux/$name/bin/luanti
	[ "$("$luanti" --version | head -1)" = "Luanti $LUANTI_VERSION (Linux)" ] || fail "doesn't start"
	timeout 120 "$luanti" --run-unittests > tests.log 2>&1 || { grep -A3 'assertion failed' tests.log; fail "unit tests" tests.log; }
	grep -q -- '-------- PostgreSQL$' tests.log || fail "PostgreSQL wasn't tested"
	mkdir -p world/worldmods/netcheck && cp /repo/trial/netcheck.lua world/worldmods/netcheck/init.lua
	echo 'name = netcheck' > world/worldmods/netcheck/mod.conf
	echo 'secure.http_mods = netcheck' > luanti.conf
	LUANTI_GAME_PATH=/repo/$SOURCE/games timeout 60 "$luanti" --server --world world --gameid devtest --config luanti.conf > server.log 2>&1
	grep -q 'HTTPS ok' server.log || { grep HTTPFetch server.log; fail "https" server.log; }
	echo "ok $PRETTY_NAME: $(grep -oE '[0-9]+ / [0-9]+ failed individual tests' tests.log), https works"
	exit 0
fi

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
rm -rf "$checked" && mkdir -p "$checked" && unzip -q "dist/luanti-$RELEASE-linux-x64.zip" -d "$checked" || exit 1
[ -z "$(find "$checked" -type l)" ] || { echo "FAILED: the zip holds links"; exit 1; }
sha256sum "dist/luanti-$RELEASE-linux-x64.zip"
run=luanvil-check-$$
trap 'docker rm -fv $(docker ps -aq --filter "name=^$run-") > /dev/null; docker network rm "$run" > /dev/null' EXIT
# With IPv6: without it "localhost" is the same address twice, and Luanti's address test fails.
docker network create --ipv6 "$run" > /dev/null || exit 1
pids=()
for n in "${!distributions[@]}"; do
	# A database for each: the tests make and change tables.
	docker run -d --name "$run-pg$n" --network "$run" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest "$POSTGRES_IMAGE" > /dev/null || exit 1
done
for n in "${!distributions[@]}"; do
	timeout 60 bash -c "until docker exec $run-pg$n pg_isready -h 127.0.0.1 -q; do sleep 1; done" || { echo "FAILED: PostgreSQL doesn't start"; exit 1; }
	timeout 900 docker run --init --name "$run-$n" --network "$run" -v "$PWD:/repo:ro" \
		-e MINETEST_POSTGRESQL_CONNECT_STRING="host=$run-pg$n user=minetest password=minetest dbname=minetest" \
		"${distributions[n]}" bash /repo/trial/check-linux.sh inside > "$checked/$n.log" 2>&1 &
	pids+=($!)
done
failed=0
for n in "${!pids[@]}"; do
	wait "${pids[n]}" || { failed=1; echo "FAILED ${distributions[n]}"; }
	cat "$checked/$n.log"
done
exit $failed
