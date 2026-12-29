#!/bin/bash
# Build Luanti as Arch packages with SQLite and PostgreSQL, with Arch's own libraries: luanti,
# luanti-server and luanti-common, in dist/.
#
#   trial/arch.sh          starts the container (needs Docker)
#   trial/arch.sh inside   what runs in it: /repo is this repository
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh

if [ "${1:-}" != inside ]; then
	bash trial/source.sh
	exec docker run --init --name "luanvil-arch-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "${PACKAGE_IMAGES[arch]}" bash /repo/trial/arch.sh inside
fi

work=$PWD/work/arch
trap 'chown -R "$OWNER" "$work" /repo/dist' EXIT
mkdir -p "$work" /build/luanti
tar -C "$SOURCE" --exclude=./.git --exclude=./bin -c . | tar -C /build/luanti -x
cp trial/arch/PKGBUILD /build/
bash trial/licences.sh /build/licences
useradd builder && chown -R builder /build # makepkg refuses to run as root
cd /build
export LUANTI_RELEASE=$RELEASE
# Arch has one version of everything, today's: all of it is brought up to date first.
{ pacman -Syu --noconfirm && pacman -S --noconfirm --needed $(bash -c '. ./PKGBUILD; echo "${makedepends[@]}"'); } > "$work/packages.log" 2>&1 || { tail "$work/packages.log"; exit 1; }
su builder -c "MAKEFLAGS=-j$(nproc) CMAKE_BUILD_PARALLEL_LEVEL=$(nproc) makepkg" > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }

# Luanti leaves out what it doesn't find without an error: look at what the programs need.
for program in luanti luantiserver; do
	needs=$(readelf -d /build/pkg/*/usr/bin/$program)
	for library in libluajit libpq libsqlite3 libcurl libcrypto; do
		[[ $needs == *$library* ]] || { echo "$program is built without $library: see $work/build.log"; exit 1; }
	done
	[[ $needs != *leveldb* ]] || { echo "LevelDB is in $program"; exit 1; }
done
cp /build/*.pkg.tar.zst /repo/dist/
cd /build && ls *.pkg.tar.zst | sed 's/^/made dist\//'
