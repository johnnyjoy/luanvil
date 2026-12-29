#!/bin/bash
# Build Luanti as Debian or Ubuntu packages with SQLite and PostgreSQL, on the release they are for and
# with that release's own libraries: luanti (the client), luanti-server and luanti-data, in dist/. They
# are for the processor of the computer that builds them.
#
#   trial/deb.sh ubuntu-24.04          starts the container; the releases are in versions.sh
#   trial/deb.sh ubuntu-24.04 inside   what runs in it: /repo is this repository
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
release=${1:-}
[[ $release == @(debian|ubuntu)-* && -n ${PACKAGE_IMAGES[$release]:-} ]] || { echo "Which release? debian-… or ubuntu-… of: ${!PACKAGE_IMAGES[*]}"; exit 1; }

if [ "${2:-}" != inside ]; then
	bash trial/source.sh
	exec docker run --init --name "luanvil-deb-$release-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "${PACKAGE_IMAGES[$release]}" bash /repo/trial/deb.sh "$release" inside
fi

work=$PWD/work/$release
version=$RELEASE-$DEB_REVISION~${release/-/}
trap 'chown -R "$OWNER" "$work" /repo/dist' EXIT
mkdir -p "$work" /build/luanti
tar -C "$SOURCE" --exclude=./.git --exclude=./bin -c . | tar -C /build/luanti -x
cp -r trial/debian /build/luanti/
bash trial/licences.sh /build/licences
cd /build/luanti
cat /build/licences/{luanti,lstrpack,tiniergltf,sha256}.txt >> debian/copyright
printf 'luanti (%s) unstable; urgency=medium\n\n  * Luanti %s with SQLite and PostgreSQL.\n\n -- JJB <james@catch22.com>  %s\n' \
	"$version" "$LUANTI_VERSION" "$(date -R)" > debian/changelog

export DEBIAN_FRONTEND=noninteractive
{ apt-get -qq update && apt-get -qq install -y --no-install-recommends dpkg-dev build-essential debhelper && apt-get -qq build-dep -y --no-install-recommends ./; } \
	> "$work/packages.log" 2>&1 || { tail "$work/packages.log"; exit 1; }
DEB_BUILD_OPTIONS="parallel=$(nproc) noautodbgsym" dpkg-buildpackage -b -us -uc > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }

# Luanti leaves out what it doesn't find without an error; what a package needs tells what is in.
holds() { # <package> <library>...
	local needs library
	needs=$(dpkg-deb -f /build/"$1_${version}"_*.deb Depends)
	for library in "${@:2}"; do
		[[ $needs == *$library* ]] || { echo "$1 is built without $library: see $work/build.log"; exit 1; }
	done
	[[ $needs != *leveldb* ]] || { echo "LevelDB is in $1"; exit 1; }
}
holds luanti libluajit libpq5 libsqlite3 libcurl libssl libopenal libvorbisfile libsdl2
holds luanti-server libluajit libpq5 libsqlite3 libcurl libssl
cp /build/*_"${version}"_*.deb /repo/dist/
cd /repo/dist && ls *_"${version}"_*.deb | sed 's/^/made dist\//'
