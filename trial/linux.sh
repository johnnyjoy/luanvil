#!/bin/bash
# Build Luanti for Linux with SQLite and PostgreSQL, on an old system so that it runs on newer
# ones, its libraries inside the program. The result is dist/luanti-<version>-linux-<processor>.zip,
# for the processor of the computer that builds it: x64 or arm64.
#
#   trial/linux.sh          starts the container (needs Docker)
#   trial/linux.sh inside   what runs in it: /repo is this repository
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh

if [ "${1:-}" != inside ]; then
	bash trial/source.sh
	exec docker run --init --name "luanvil-linux-$$" -v "$PWD:/repo" -e OWNER="$(id -u):$(id -g)" "$LINUX_IMAGE" bash /repo/trial/linux.sh inside
fi

work=$PWD/work/linux-$LUANTI_VERSION
cache=$PWD/work/vcpkg-cache
name=luanti-$LUANTI_VERSION-linux-$PROCESSOR
trial=$PWD/trial
triplet=$PROCESSOR-linux-luanvil
vcpkg=$PWD/work/vcpkg-${VCPKG_COMMIT:0:12}
trap 'chown -R "$OWNER" "$work" "$cache" "$vcpkg" "/repo/$SOURCE" /repo/dist' EXIT
mkdir -p "$work" "$cache" "$vcpkg"

# What the player's system has (display, sound): only its headers are used, to open it when the game runs.
dnf -q -y --enablerepo=powertools install zip unzip tar bison flex perl perl-IPC-Cmd autoconf-archive gperf \
	libX11-devel libXext-devel libXft-devel libXcursor-devel libXi-devel libXrandr-devel libXScrnSaver-devel libXfixes-devel \
	wayland-devel wayland-protocols-devel libxkbcommon-devel mesa-libEGL-devel mesa-libGL-devel libglvnd-devel \
	pulseaudio-libs-devel alsa-lib-devel dbus-devel ibus-devel > "$work/packages.log" 2>&1 || { tail "$work/packages.log"; exit 1; }
# vcpkg wants Python 3.7 or newer (the system has 3.6), and gmp the autoconf archive where the
# image's own, newer autotools look.
ln -sf /opt/python/cp312-cp312/bin/python3 /usr/local/bin/python3
export PATH=/opt/python/cp312-cp312/bin:$PATH
cp -n /usr/share/aclocal/ax_*.m4 /usr/local/share/aclocal/
git config --global --add safe.directory '*'

if [ ! -x "$vcpkg/vcpkg" ]; then
	[ -d "$vcpkg/.git" ] || git clone -q https://github.com/microsoft/vcpkg.git "$vcpkg"
	git -C "$vcpkg" checkout -q "$VCPKG_COMMIT"
	"$vcpkg/bootstrap-vcpkg.sh" -disableMetrics > /dev/null
fi
export VCPKG_DEFAULT_BINARY_CACHE=$cache

libraries=$work/build/vcpkg_installed/$triplet/lib
indirect=$(printf "$libraries/lib%s.a " curl ssl crypto fmt bz2 brotlidec brotlicommon z)
# CUSTOM_…DIR: everything beside bin/, as in the Windows zip, and never the system's /usr/share/luanti.
# LUA_LIBRARY: Luanti looks for vcpkg's LuaJIT by the name it has on Windows alone.
# OpenGL_GL_PREFERENCE: every desktop has libGL.so.1, not every one libOpenGL.so.0.
# CXX_STANDARD_LIBRARIES: what our libraries need themselves; Luanti names only those it calls.
# POSITION_INDEPENDENT_CODE, -pie, relro, now: harder to attack, as distributions build their programs.
# -pthread: with glibc older than 2.34, zstd isn't found without it.
cmake --fresh -S "$SOURCE" -B "$work/build" -DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_TOOLCHAIN_FILE="$vcpkg/scripts/buildsystems/vcpkg.cmake" -DVCPKG_MANIFEST_DIR="$trial/manifest" \
	-DVCPKG_OVERLAY_TRIPLETS="$trial/triplets" -DVCPKG_OVERLAY_PORTS="$trial/ports" -DVCPKG_TARGET_TRIPLET=$triplet -DVCPKG_HOST_TRIPLET=$triplet \
	-DBUILD_SERVER=TRUE -DRUN_IN_PLACE=FALSE -DCUSTOM_SHAREDIR=. -DCUSTOM_BINDIR=bin -DCUSTOM_LOCALEDIR=locale -DCUSTOM_DOCDIR=doc -DCUSTOM_EXAMPLE_CONF_DIR=. \
	-DCUSTOM_MANDIR=unix/man -DCUSTOM_XDG_APPS_DIR=unix/applications -DCUSTOM_ICONDIR=unix/icons \
	-DREQUIRE_LUAJIT=TRUE -DLUA_LIBRARY="$libraries/libluajit-5.1.a" \
	-DENABLE_LEVELDB=OFF -DENABLE_REDIS=OFF -DENABLE_SPATIAL=OFF -DENABLE_CURSES=OFF -DENABLE_UPDATE_CHECKER=FALSE \
	-DCMAKE_C_FLAGS=-pthread -DCMAKE_CXX_FLAGS=-pthread -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
	-DCMAKE_EXE_LINKER_FLAGS="-pie -Wl,-z,relro,-z,now -static-libstdc++ -static-libgcc -Wl,--as-needed" \
	-DOpenGL_GL_PREFERENCE=LEGACY "-DCMAKE_CXX_STANDARD_LIBRARIES=-Wl,--start-group $indirect -Wl,--end-group -ldl" \
	-DCMAKE_INSTALL_PREFIX="$work/$name" > "$work/configure.log" 2>&1 || { tail -40 "$work/configure.log"; exit 1; }
grep -q 'PostgreSQL backend enabled' "$work/configure.log" || { echo "Configured without PostgreSQL: see $work/configure.log"; exit 1; }
cmake --build "$work/build" -j"$(nproc)" > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }
rm -rf "$work/$name"
cmake --install "$work/build" --strip > "$work/install.log"
rm -f "$work/$name"/bin/minetest{,server} # links to the old names: the launcher takes no links
bash "$trial/licences.sh" "$work/$name/licences" "$work/build/vcpkg_installed" $triplet
cd "$work" && rm -f "/repo/dist/luanti-$RELEASE-linux-$PROCESSOR.zip" && zip -q -r "/repo/dist/luanti-$RELEASE-linux-$PROCESSOR.zip" "$name"
echo "made dist/luanti-$RELEASE-linux-$PROCESSOR.zip"
