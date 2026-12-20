#!/usr/bin/env bash
# Install everything needed to build the NOVA OS ISO (Debian/Ubuntu host).
set -euo pipefail

if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo $0" >&2; exit 1; fi
if ! command -v apt-get >/dev/null; then echo "This script needs a Debian/Ubuntu host." >&2; exit 1; fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  live-build debootstrap debian-archive-keyring squashfs-tools xorriso \
  isolinux syslinux syslinux-utils syslinux-common \
  grub-pc-bin grub-efi-amd64-bin grub-common mtools dosfstools \
  rsync curl ca-certificates git shellcheck libxml2-utils

# Optional smoke-test tools (not fatal if unavailable)
apt-get install -y --no-install-recommends qemu-system-x86 ovmf || \
  echo "WARN: qemu/ovmf not installed; 'test.sh boot' will be unavailable."

echo "Dependencies installed."
