#!/usr/bin/env bash
# Build the NOVA OS live/installer ISO with live-build.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
VERSION="${NOVA_VERSION:-$(cat "$ROOT/VERSION")}"
LOG="$BUILD/build.log"

if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo $0" >&2; exit 1; fi
for c in lb debootstrap xorriso mksquashfs; do
  command -v "$c" >/dev/null || { echo "Missing '$c'. Run scripts/install-dependencies.sh" >&2; exit 1; }
done

mkdir -p "$BUILD" "$DIST"
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1
trap 'echo "BUILD FAILED. See $LOG (last lines above)."' ERR

echo "== NOVA OS build $VERSION =="
cd "$BUILD"
lb clean --purge 2>/dev/null || true
rm -rf config

lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --parent-archive-areas "main contrib non-free-firmware" \
  --mirror-bootstrap "http://deb.debian.org/debian/" \
  --mirror-chroot "http://deb.debian.org/debian/" \
  --mirror-chroot-security "http://security.debian.org/debian-security/" \
  --mirror-binary "http://deb.debian.org/debian/" \
  --security true \
  --updates true \
  --binary-images iso-hybrid \
  --bootloaders "grub-efi,syslinux" \
  --debian-installer none \
  --apt-recommends false \
  --compression xz \
  --iso-application "NOVA OS" \
  --iso-publisher "NOVA OS Project" \
  --iso-volume "NOVA-OS" \
  --bootappend-live "boot=live components quiet splash username=user hostname=nova" \
  --memtest none

# Overlay our configuration (package lists, hooks, included files)
rsync -a "$ROOT/system/live-build/config/" "$BUILD/config/"

echo "== lb build (this takes a while) =="
lb build

ISO="$(ls -1 "$BUILD"/*.iso 2>/dev/null | head -n1 || true)"
[[ -n "$ISO" ]] || { echo "No ISO produced." >&2; exit 1; }

"$ROOT/scripts/create-iso.sh" "$ISO" "$VERSION"
echo "== Done. Output in $DIST =="
