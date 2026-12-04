#!/usr/bin/env bash
# Optional: builds a plain resource pack (sky shader only, no outline, no Fabric needed).
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=build/skyonly; rm -rf "$OUT" && mkdir -p "$OUT"
cp -r src/main/resources/assets "$OUT/"
cp LICENSE NOTICE.md "$OUT/"
echo '{ "pack": { "pack_format": 75, "description": "Phantom Sky - sky only (Minecraft 1.21.11)" } }' > "$OUT/pack.mcmeta"
( cd "$OUT" && zip -q -r -X ../phantom-sky-sky-only-resourcepack.zip . )
echo "Built build/phantom-sky-sky-only-resourcepack.zip"
