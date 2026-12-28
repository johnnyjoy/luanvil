#!/bin/bash
# Fetch Luanti's source at the pinned commit into work/luanti.
set -euo pipefail
cd "$(dirname "$0")/.." && . trial/versions.sh
[ -d work/luanti ] || git clone -q --depth 1 --branch "$LUANTI_VERSION" https://github.com/luanti-org/luanti.git work/luanti
[ "$(git -C work/luanti rev-parse HEAD)" = "$LUANTI_COMMIT" ] || { echo "Luanti's source isn't the pinned commit"; exit 1; }
