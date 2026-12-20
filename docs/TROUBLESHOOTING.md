# Troubleshooting

**Build fails at debootstrap / cannot reach mirror** - check internet, try again; set a nearer
mirror by editing `scripts/build.sh` (`--mirror-*`). Full log: `build/build.log`.

**`lb: command not found`** - run `sudo scripts/install-dependencies.sh`.

**Out of disk space during build** - you need ~15 GB free. Delete `build/` and retry.

**Package not found during build** - a package name may differ on your target release. The
log names it; fix `system/live-build/config/package-lists/nova.list.chroot` and rebuild.

**Black screen in VirtualBox** - use Graphics Controller VMSVGA, disable 3D, 128 MB video RAM.

**Slow / sluggish on 2 GB RAM** - run `nova-lowend on` in a terminal (disables compositing).

**A Windows program does not run** - not all do. Check https://appdb.winehq.org/. Try
`winetricks` for missing runtimes, and run from terminal (`wine app.exe`) to read errors.

**No Wi-Fi** - firmware for some chips is non-free; add the matching `firmware-*` package.

When reporting a bug include: host OS, VM software + version, ISO version, steps, and log.
