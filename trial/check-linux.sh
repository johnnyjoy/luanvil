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
distributions=(debian:12 debian:13 ubuntu:22.04 ubuntu:26.04 fedora:latest opensuse/tumbleweed almalinux:9)
[ "$PROCESSOR" = x64 ] && distributions+=(archlinux:latest) # Arch has no official ARM
checked=$PWD/work/check-linux
name=luanti-$LUANTI_VERSION-linux-$PROCESSOR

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
	failed=0
	for program in luanti luantiserver; do bash /repo/trial/try.sh "/repo/work/check-linux/$name/bin/$program" || failed=1; done
	exit $failed
fi

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
rm -rf "$checked" && mkdir -p "$checked" && unzip -q "dist/luanti-$RELEASE-linux-$PROCESSOR.zip" -d "$checked" || exit 1
[ -z "$(find "$checked" -type l)" ] || { echo "FAILED: the zip holds links"; exit 1; }
sha256sum "dist/luanti-$RELEASE-linux-$PROCESSOR.zip"
run=luanvil-check-$$
trap 'docker rm -fv $(docker ps -aq --filter "name=^$run-") > /dev/null; docker network rm "$run" > /dev/null' EXIT
# With IPv6: without it "localhost" is the same address twice, and Luanti's address test fails.
docker network create --ipv6 "$run" > /dev/null || exit 1
pids=()
for n in "${!distributions[@]}"; do
	# A PostgreSQL for each, and in it a database for each program: the tests make and change tables.
	docker run -d --name "$run-pg$n" --network "$run" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest "$POSTGRES_IMAGE" > /dev/null || exit 1
done
for n in "${!distributions[@]}"; do
	timeout 60 bash -c "until docker exec $run-pg$n pg_isready -h 127.0.0.1 -q; do sleep 1; done" || { echo "FAILED: PostgreSQL doesn't start"; exit 1; }
	for program in luanti luantiserver; do docker exec "$run-pg$n" createdb -U minetest $program || exit 1; done
	timeout 900 docker run --init --name "$run-$n" --network "$run" -v "$PWD:/repo:ro" \
		-e POSTGRES="host=$run-pg$n user=minetest password=minetest" \
		"${distributions[n]}" bash /repo/trial/check-linux.sh inside > "$checked/$n.log" 2>&1 &
	pids+=($!)
done
failed=0
for n in "${!pids[@]}"; do
	wait "${pids[n]}" || { failed=1; echo "FAILED ${distributions[n]}"; }
	cat "$checked/$n.log"
done
exit $failed
