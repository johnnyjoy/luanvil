#!/bin/bash
# Run dist/'s Linux zip on several distributions at once: does it start, do its tests pass (the map
# in PostgreSQL too), and can it download over https? Exits with an error when any of it fails.
#
#   trial/check-linux.sh          starts a PostgreSQL and one container for each distribution
#   trial/check-linux.sh inside   what runs in each: /repo is this repository
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
distributions=(debian:12 debian:13 ubuntu:22.04 ubuntu:26.04 fedora:latest archlinux:latest opensuse/tumbleweed almalinux:9)

if [ "${1:-}" = inside ]; then
	. /etc/os-release
	# What a desktop has and a bare container lacks.
	case "$ID ${ID_LIKE:-}" in
		*debian*) apt-get -qq update && apt-get -qq install -y --no-install-recommends libgl1 ca-certificates ;;
		*suse*) zypper -q -n install Mesa-libGL1 ca-certificates-mozilla ;;
		*fedora* | *rhel*) dnf -q -y install libglvnd-glx ca-certificates ;;
		*arch*) pacman -Sy --noconfirm libglvnd ca-certificates ;;
	esac > /dev/null 2>&1
	luanti=$PWD/work/check/luanti-$LUANTI_VERSION-linux-x64/bin/luanti
	here=$(mktemp -d) && cd "$here" && export HOME=$here
	fail() { echo "FAILED $PRETTY_NAME: $1"; tail -5 "${2:-/dev/null}"; exit 1; }
	[ "$("$luanti" --version | head -1)" = "Luanti $LUANTI_VERSION (Linux)" ] || fail "doesn't start"
	"$luanti" --run-unittests > tests.log 2>&1 || fail "unit tests" tests.log
	grep -q -- '-------- PostgreSQL$' tests.log || fail "PostgreSQL wasn't tested"
	mkdir -p world/worldmods/netcheck && cp /repo/trial/netcheck.lua world/worldmods/netcheck/init.lua
	echo 'name = netcheck' > world/worldmods/netcheck/mod.conf
	echo 'secure.http_mods = netcheck' > luanti.conf
	LUANTI_GAME_PATH=/repo/work/luanti/games timeout 60 "$luanti" --server --world world --gameid devtest --config luanti.conf > server.log 2>&1
	grep -q 'HTTPS ok' server.log || fail "https" server.log
	echo "ok $PRETTY_NAME"
	exit 0
fi

rm -rf work/check && mkdir -p work/check && unzip -q "dist/luanti-$LUANTI_VERSION-linux-x64.zip" -d work/check || exit 1
[ -z "$(find work/check -type l)" ] || { echo "FAILED: the zip holds links"; exit 1; }
run=luanvil-check-$$
# With IPv6: without it "localhost" is the same address twice, and Luanti's address test fails.
docker network create --ipv6 "$run" > /dev/null
trap 'docker rm -f $(docker ps -aq --filter "name=$run") > /dev/null; docker network rm "$run" > /dev/null' EXIT
failed=0
pids=()
for n in "${!distributions[@]}"; do
	# A database for each: the tests make and change tables.
	docker run -d --name "$run-pg$n" --network "$run" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest postgres:17-alpine > /dev/null
done
for n in "${!distributions[@]}"; do
	until docker exec "$run-pg$n" pg_isready -h 127.0.0.1 -q; do sleep 1; done
	docker run --name "$run-$n" --network "$run" -v "$PWD:/repo:ro" \
		-e MINETEST_POSTGRESQL_CONNECT_STRING="host=$run-pg$n user=minetest password=minetest dbname=minetest" \
		"${distributions[n]}" bash /repo/trial/check-linux.sh inside &
	pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
exit $failed
