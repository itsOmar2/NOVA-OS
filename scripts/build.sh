#!/usr/bin/env bash
# Build the NOVA OS live/installer ISO with live-build.
# If the host is not Debian 13 (e.g. Ubuntu, GitHub runners), the build is
# re-run inside a privileged debian:trixie Docker container, because older
# live-build versions do not support the options we use.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
VERSION="${NOVA_VERSION:-$(cat "$ROOT/VERSION")}"
LOG="$BUILD/build.log"

if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo $0" >&2; exit 1; fi

# ---------------------------------------------------------------------------
# Step 0: make sure we run on Debian 13 (trixie), otherwise use Docker
# ---------------------------------------------------------------------------
HOST_ID=""; HOST_VER=""
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  HOST_ID="$(. /etc/os-release; echo "${ID:-}")"
  # shellcheck disable=SC1091
  HOST_VER="$(. /etc/os-release; echo "${VERSION_ID:-}")"
fi

if [[ "${NOVA_IN_CONTAINER:-0}" != "1" && ! ( "$HOST_ID" == "debian" && "$HOST_VER" == "13" ) ]]; then
  if command -v docker >/dev/null 2>&1; then
    echo "== Host is ${HOST_ID:-unknown} ${HOST_VER:-?}, not Debian 13. Building inside debian:trixie container =="
    mkdir -p "$BUILD" "$DIST"
    docker run --rm --privileged \
      -v "$ROOT":/work -w /work \
      -e NOVA_IN_CONTAINER=1 \
      -e NOVA_VERSION="$VERSION" \
      -e DEBIAN_FRONTEND=noninteractive \
      debian:trixie \
      bash -c "bash ./scripts/install-dependencies.sh && bash ./scripts/build.sh"
    exit $?
  else
    echo "WARNING: host is not Debian 13 and Docker is not available." >&2
    echo "         live-build on this host may be too old. Use Debian 13 or install Docker." >&2
  fi
fi

# ---------------------------------------------------------------------------
# Step 1: native build (Debian 13 host or inside the container)
# ---------------------------------------------------------------------------
if ! command -v file >/dev/null 2>&1; then
  apt-get update && apt-get install -y --no-install-recommends file
fi
for c in lb debootstrap xorriso mksquashfs rsync; do
  command -v "$c" >/dev/null || { echo "Missing '$c'. Run scripts/install-dependencies.sh" >&2; exit 1; }
done

mkdir -p "$BUILD" "$DIST"
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1
trap 'echo "BUILD FAILED. See $LOG (last lines above)."' ERR

echo "== NOVA OS build $VERSION =="
echo "== live-build version: $(lb --version 2>/dev/null || echo unknown) =="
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
  --chroot-squashfs-compression-type xz \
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

bash "$ROOT/scripts/create-iso.sh" "$ISO" "$VERSION"
echo "== Done. Output in $DIST =="
