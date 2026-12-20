# NOVA OS

**A New Experience. Without Limits.**

A lightweight, macOS-inspired Linux distribution for old and low-end computers,
with Windows `.exe` compatibility through Wine.

> **Status: Phase 1 (Foundation).** This repository builds a bootable live/installer
> ISO from Debian 13 "trixie" using `live-build`. The NOVA look and feel is currently
> XFCE + Plank + Arc/Papirus theming. Custom NOVA apps are planned later phases.
> Nothing here is claimed to work until tested; see `docs/TESTING.md` for the checklist.

## What's in the image

| Area | Choice |
|---|---|
| Base | Debian 13 stable, `live-build`, GRUB (UEFI) + syslinux (BIOS) |
| Desktop | XFCE (xfwm4, xfce4-panel as top bar), Plank dock, LightDM |
| Look | Arc dark theme, Papirus icons, purple accent (themes/ + skel config) |
| Files | Thunar + archive plugin + gvfs (USB, network shares, trash) |
| Browser | Firefox ESR |
| Windows apps | Wine, winetricks; `.exe` double-click handler |
| Store | GNOME Software + Flatpak + Flathub |
| Installer | Calamares |
| VM | open-vm-tools, spice-vdagent (VirtualBox: use VMSVGA, see docs) |
| Low RAM | zram, low swappiness, `nova-lowend` toggle for compositor/animations |
| Security | ufw firewall enabled, unattended security upgrades, sudo user |

## Build

On Debian 12/13 or Ubuntu 22.04+ (needs root, ~15 GB free disk, internet):

```bash
git clone <your-repo-url> NOVA-OS && cd NOVA-OS
sudo ./scripts/install-dependencies.sh
sudo ./scripts/build.sh
./scripts/test.sh iso        # validates the ISO in dist/
```

Output: `dist/nova-os-<version>-amd64.iso` plus a `.sha256` file. Build log: `build/build.log`.

## Install in a VM

See [docs/VIRTUALBOX.md](docs/VIRTUALBOX.md) and [docs/VMWARE.md](docs/VMWARE.md).
Problems? [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Live session login

User `user`, password `live` (live session only). Set a real password in the installer.

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md).

## Windows compatibility disclaimer

Wine does not run every Windows program. Many games with anti-cheat, apps that need
kernel drivers, and some DRM-protected software will not work. Check
[WineHQ AppDB](https://appdb.winehq.org/) before relying on an app.
