# Installing NOVA OS in VirtualBox

1. **New** VM: Type *Linux*, Version *Debian (64-bit)*.
2. RAM: 2048 MB minimum (4096 recommended). CPUs: 2. Disk: 20 GB+ (dynamically allocated).
3. Settings > System > Motherboard: tick **Enable EFI** for UEFI (leave unticked for BIOS).
4. Settings > Display: Video memory 128 MB, **Graphics Controller: VMSVGA**, 3D acceleration **off** at first.
5. Settings > Storage: attach `nova-os-<version>-amd64.iso` to the optical drive.
6. Start the VM. Choose the live entry; log in is automatic (user `user`, password `live`).
7. Launch **Install** (Calamares) from the menu and follow the steps.
8. After install, remove the ISO and reboot.

Notes: screen auto-resize relies on VMSVGA with the in-kernel driver. Shared clipboard /
shared folders from VirtualBox Guest Additions are **not yet bundled** (Debian trixie does not
ship the VirtualBox guest packages in main); this is on the roadmap. Check results and record them in `docs/TESTING.md`.
