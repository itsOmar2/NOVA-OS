# Installing NOVA OS in VMware (Workstation / Player / Fusion)

1. Create a new VM, "Installer disc image file (iso)" = the NOVA ISO.
2. Guest OS: Linux > Debian 12.x 64-bit (or latest Debian listed).
3. Disk: 20 GB+, RAM 2048 MB (4096 recommended), 2 processors.
4. Optional UEFI: VM Settings > Options > Advanced > Firmware type: UEFI.
5. Boot, run the **Install** launcher (Calamares), reboot after install.

`open-vm-tools-desktop` is included: it provides dynamic resolution, shared clipboard,
drag and drop and shared folders (enable Shared Folders in VM settings).
