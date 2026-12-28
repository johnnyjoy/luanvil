#!/bin/bash
# Install dist/'s packages for a release over that release's own Luanti, as a player would, and try
# them with a PostgreSQL: the game and the server each in a container of its own. What they said is
# kept in work/deb-<release>/check-<package>.log.
#
#   trial/check-deb.sh ubuntu-24.04                    starts a PostgreSQL and the containers
#   trial/check-deb.sh ubuntu-24.04 inside <package>   what runs in each: /repo is this repository
set -uo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
release=${1:-}
[ -n "$release" ] && [ -n "${DEB_IMAGES[$release]:-}" ] || { echo "Which release? ${!DEB_IMAGES[*]}"; exit 1; }
declare -A programs=([luanti]=luanti [luanti-server]=luantiserver)

if [ "${2:-}" = inside ]; then
	package=$3
	version=$RELEASE-$DEB_REVISION~${release/-/}
	export DEBIAN_FRONTEND=noninteractive
	{ apt-get -qq update && apt-get -qq install -y --no-install-recommends "${package/luanti/minetest}" ca-certificates &&
		apt-get -qq install -y --no-install-recommends "/repo/dist/${package}_${version}_$(dpkg --print-architecture).deb" "/repo/dist/luanti-data_${version}_all.deb"; } \
		> /tmp/packages.log 2>&1 || { tail /tmp/packages.log; exit 1; }
	if [ "$package" = luanti-server ] && ldd /usr/games/luantiserver | grep -E 'libGL|libOpenGL|libX11|libSDL|libopenal'; then
		echo "FAILED: the server needs graphics or sound"; exit 1
	fi
	exec bash /repo/trial/try.sh "/usr/games/${programs[$package]}"
fi

bash trial/source.sh || exit 1 # its games/devtest is the world the https check runs
run=luanvil-check-deb-$release-$$
trap 'docker rm -fv $(docker ps -aq --filter "name=^$run-") > /dev/null; docker network rm "$run" > /dev/null' EXIT
# With IPv6: without it "localhost" is the same address twice, and Luanti's address test fails.
docker network create --ipv6 "$run" > /dev/null || exit 1
docker run -d --name "$run-pg" --network "$run" -e POSTGRES_USER=minetest -e POSTGRES_PASSWORD=minetest "$POSTGRES_IMAGE" > /dev/null || exit 1
timeout 60 bash -c "until docker exec $run-pg pg_isready -h 127.0.0.1 -q; do sleep 1; done" || { echo "FAILED: PostgreSQL doesn't start"; exit 1; }
pids=()
for package in "${!programs[@]}"; do
	docker exec "$run-pg" createdb -U minetest "${programs[$package]}" || exit 1
	timeout 900 docker run --init --name "$run-$package" --network "$run" -v "$PWD:/repo:ro" -e POSTGRES="host=$run-pg user=minetest password=minetest" \
		"${DEB_IMAGES[$release]}" bash /repo/trial/check-deb.sh "$release" inside "$package" > "work/deb-$release/check-$package.log" 2>&1 &
	pids+=($!)
done
failed=0
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
cat "work/deb-$release"/check-*.log
exit $failed
