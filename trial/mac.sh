#!/usr/bin/env bash
# Build Luanti for the Mac with SQLite and PostgreSQL, its libraries inside the program. The result is
# dist/luanti_<version>_macos_<processor>.zip, for the processor of the Mac that builds it: arm64 or x86_64.
#
#   trial/mac.sh      on a Mac with Xcode and Homebrew, and from Homebrew: bash flock autoconf automake
#                     autoconf-archive libtool bison nasm pkgconf
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
bash trial/source.sh

work=$PWD/work/mac-$LUANTI_VERSION
trial=$PWD/trial
triplet=$PROCESSOR-osx-luanvil
vcpkg=$PWD/work/vcpkg-${VCPKG_COMMIT:0:12}
zip=$PWD/dist/luanti_${RELEASE}_macos_$(uname -m).zip
export VCPKG_DEFAULT_BINARY_CACHE=$PWD/work/vcpkg-cache MACOSX_DEPLOYMENT_TARGET=12.3
mkdir -p "$work" "$VCPKG_DEFAULT_BINARY_CACHE"
# The Mac's own bison is from 2006; Homebrew keeps the newer one off the PATH.
export PATH=$(brew --prefix bison)/bin:$PATH

if [ ! -x "$vcpkg/vcpkg" ]; then
	[ -d "$vcpkg/.git" ] || git clone -q https://github.com/microsoft/vcpkg.git "$vcpkg"
	git -C "$vcpkg" checkout -q "$VCPKG_COMMIT"
	"$vcpkg/bootstrap-vcpkg.sh" -disableMetrics > /dev/null
fi

libraries=$work/build/vcpkg_installed/$triplet/lib
# What our libraries need themselves; Luanti names only those it calls.
indirect=$(printf "$libraries/lib%s.a " curl ssl crypto fmt bz2 brotlidec brotlicommon z)
frameworks=$(printf -- '-framework %s ' AudioToolbox AudioUnit CoreAudio CoreFoundation CoreServices Security SystemConfiguration)
# FIND_FRAMEWORK: our OpenAL Soft, not the Mac's old OpenAL.
# frame-pointer: on Intel, Luanti's -fomit-frame-pointer makes errors crash the program (docs/recipe.md, Mac).
cmake --fresh -S "$SOURCE" -B "$work/build" -DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_TOOLCHAIN_FILE="$vcpkg/scripts/buildsystems/vcpkg.cmake" -DVCPKG_MANIFEST_DIR="$trial/manifest" \
	-DVCPKG_OVERLAY_TRIPLETS="$trial/triplets" -DVCPKG_TARGET_TRIPLET="$triplet" -DVCPKG_HOST_TRIPLET="$triplet" \
	-DCMAKE_OSX_DEPLOYMENT_TARGET=$MACOSX_DEPLOYMENT_TARGET -DCMAKE_FIND_FRAMEWORK=LAST -DRUN_IN_PLACE=FALSE \
	-DREQUIRE_LUAJIT=TRUE -DLUA_LIBRARY="$libraries/libluajit-5.1.a" \
	-DENABLE_LEVELDB=OFF -DENABLE_REDIS=OFF -DENABLE_SPATIAL=OFF -DENABLE_CURSES=OFF -DENABLE_UPDATE_CHECKER=FALSE \
	"-DCMAKE_CXX_FLAGS=-Xclang -mframe-pointer=all" \
	"-DCMAKE_CXX_STANDARD_LIBRARIES=$indirect $frameworks" \
	-DCMAKE_INSTALL_PREFIX="$work/app" > "$work/configure.log" 2>&1 || { tail -60 "$work/configure.log"; exit 1; }
grep -q 'PostgreSQL backend enabled' "$work/configure.log" || { echo "Configured without PostgreSQL: see $work/configure.log"; exit 1; }
cmake --build "$work/build" -j"$(sysctl -n hw.logicalcpu)" > "$work/build.log" 2>&1 || { grep -E 'error|Undefined|"_|ld:' "$work/build.log" | head -60; tail -20 "$work/build.log"; exit 1; }
rm -rf "$work/app"
cmake --install "$work/build" > "$work/install.log" 2>&1 || { tail -30 "$work/install.log"; exit 1; }

app=$work/app/luanti.app
rm -f "$app/Contents/MacOS/minetest" # a link to the old name: the launcher takes no links
bash "$trial/licences.sh" "$app/Contents/Resources/licences" "$work/build/vcpkg_installed" "$triplet"
# Everything it needs must be the Mac's own: nothing of this computer's Homebrew.
if otool -L "$app/Contents/MacOS/luanti" | tail -n +2 | grep -vE '^\s+(/usr/lib/|/System/Library/)'; then echo "It needs the libraries above"; exit 1; fi
# Installing changes the program after the linker signed it. "-" is no one's name: enough to run.
codesign --force --deep -s - "$app"
rm -f "$zip" && cd "$work/app" && zip -q -r "$zip" luanti.app
echo "made dist/${zip##*/}"
