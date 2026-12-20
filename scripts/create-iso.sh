#!/usr/bin/env bash
# Finalize an ISO produced by live-build: rename, checksum, validate.
# Usage: create-iso.sh <path-to-iso> <version>
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${1:?usage: $0 <iso> <version>}"
VERSION="${2:?usage: $0 <iso> <version>}"
DIST="$ROOT/dist"
OUT="$DIST/nova-os-${VERSION}-amd64.iso"

mkdir -p "$DIST"
cp -f "$SRC" "$OUT"
( cd "$DIST" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256" )

# Validation: must be an ISO9660 image with a bootable (hybrid) layout
file "$OUT" | grep -qiE 'ISO 9660' || { echo "Not an ISO 9660 image" >&2; exit 1; }
if command -v xorriso >/dev/null; then
  xorriso -indev "$OUT" -report_el_torito as_mkisofs >/dev/null 2>&1 || { echo "No El Torito boot record" >&2; exit 1; }
fi
SIZE=$(stat -c %s "$OUT")
echo "ISO:    $OUT"
echo "Size:   $((SIZE/1024/1024)) MiB"
echo "SHA256: $(cut -d' ' -f1 "$OUT.sha256")"
