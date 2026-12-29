#!/bin/bash
# Build Luanti as Fedora or openSUSE packages with SQLite and PostgreSQL, on the release they are for
# and with that release's own libraries: luanti (the client), its server and luanti-data, in dist/.
# They are for the processor of the computer that builds them.
#
#   trial/rpm.sh fedora-45          starts the container; the releases are in versions.sh
#   trial/rpm.sh fedora-45 inside   what runs in it: /repo is this repository
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
release=${1:-}
[[ $release == @(fedora|opensuse)-* && -n ${PACKAGE_IMAGES[$release]:-} ]] || { echo "Which release? fedora-… or opensuse-… of: ${!PACKAGE_IMAGES[*]}"; exit 1; }

if [ "${2:-}" != inside ]; then
	bash trial/source.sh
	exec docker run --init --name "luanvil-$release-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "${PACKAGE_IMAGES[$release]}" bash /repo/trial/rpm.sh "$release" inside
fi

work=$PWD/work/$release
trap 'chown -R "$OWNER" "$work" /repo/dist' EXIT
mkdir -p "$work" /build/SOURCES/luanti
rpm_options=(--define "_topdir /build" --define "luanti_release $RELEASE")
install() { if command -v zypper; then ZYPP_SINGLE_RPMTRANS=1 zypper -q -n install --no-recommends "$@"; else dnf -q -y install --setopt=install_weak_deps=False "$@"; fi; }
{ install rpm-build tar gzip && install $(rpmspec "${rpm_options[@]}" -q --buildrequires trial/rpm/luanti.spec); } > "$work/packages.log" 2>&1 || { tail "$work/packages.log"; exit 1; }
tar -C "$SOURCE" --exclude=./.git --exclude=./bin -c . | tar -C /build/SOURCES/luanti -x
bash trial/licences.sh /build/SOURCES/luanti/licences
rpmbuild "${rpm_options[@]}" -bb trial/rpm/luanti.spec > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }

# Luanti leaves out what it doesn't find without an error; what a package needs tells what is in.
for package in /build/RPMS/"$(uname -m)"/*.rpm; do
	needs=$(rpm -qp --requires "$package")
	for library in libluajit libpq libsqlite3 libcurl libcrypto; do
		[[ $needs == *$library* ]] || { echo "${package##*/} is built without $library: see $work/build.log"; exit 1; }
	done
	[[ $needs != *leveldb* ]] || { echo "LevelDB is in ${package##*/}"; exit 1; }
done
cp /build/RPMS/*/*.rpm /repo/dist/
cd /build/RPMS && ls */*.rpm | sed 's/^[^/]*/made dist/'
