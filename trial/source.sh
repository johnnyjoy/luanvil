#!/bin/bash
# Fetch Luanti's source at the pinned commit. The other scripts call this; it does nothing twice.
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
mkdir -p work dist
exec 9> work/source.lock && flock 9 # two builds may start at once
if [ ! -d "$SOURCE" ]; then
	rm -rf "$SOURCE.coming"
	git clone -q -c advice.detachedHead=false --depth 1 --branch "$LUANTI_VERSION" https://github.com/luanti-org/luanti.git "$SOURCE.coming"
	mv "$SOURCE.coming" "$SOURCE"
fi
[ "$(git -c safe.directory='*' -C "$SOURCE" rev-parse HEAD)" = "$LUANTI_COMMIT" ] || { echo "$SOURCE isn't the pinned commit"; exit 1; }
