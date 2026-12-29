#!/usr/bin/env bash
# Put the licences of what a build holds into a folder: Luanti's, those of the parts in Luanti's source that
# its LICENSE.txt leaves out, and with vcpkg those of its libraries. The builds call this:
#
#   trial/licences.sh <folder> [<vcpkg_installed> <triplet>]
set -euo pipefail
. "$(dirname "$0")/versions.sh"
folder=$1
source=$(cd "$(dirname "$0")/.." && pwd)/$SOURCE
mkdir -p "$folder"
cp "$source/LICENSE.txt" "$folder/luanti.txt"
cp "$source/doc/lgpl-2.1.txt" "$folder/"
cp "$source/lib/lstrpack/LICENSE.txt" "$folder/lstrpack.txt"
cp "$source/lib/tiniergltf/Readme.md" "$folder/tiniergltf.txt"
sed -n '2,/\*\//p' "$source/lib/sha256/sha256.c" > "$folder/sha256.txt"
cat > "$folder/sources.txt" <<END
Unofficial build of Luanti $LUANTI_VERSION, its source unchanged.
Luanti's source:  https://github.com/luanti-org/luanti/tree/$LUANTI_COMMIT
How it was built: https://github.com/johnnyjoy/luanvil, which names every library's version and source.
END
[ $# -gt 1 ] || exit 0
for list in "$2"/vcpkg/info/*_"$3".list; do
	library=${list##*/} library=${library%%_*}
	# Only what can be linked, not vcpkg's tools. A library without its licence stops the build here.
	if grep -qE "^$3/lib/.*\.a$" "$list"; then cp "$2/$3/share/$library/copyright" "$folder/$library.txt"; fi
done
