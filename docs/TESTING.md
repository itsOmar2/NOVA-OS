# Testing checklist

Fill in after each real test. Unchecked means untested.

| Test | VirtualBox | VMware |
|---|---|---|
| ISO boots (BIOS) | [ ] | [ ] |
| ISO boots (UEFI) | [ ] | [ ] |
| Installation completes | [ ] | [ ] |
| First boot to desktop | [ ] | [ ] |
| Dock + top bar appear | [ ] | [ ] |
| Ethernet works | [ ] | [ ] |
| Firefox loads HTTPS sites / YouTube | [ ] | [ ] |
| Thunar: copy/move/trash/ZIP | [ ] | [ ] |
| Install an app from Software | [ ] | [ ] |
| Audio | [ ] | [ ] |
| Resolution change | [ ] | [ ] |
| Double-click a .exe (Wine) | [ ] | [ ] |
| Idle RAM at 2 GB (`free -m`): ____ MB | [ ] | [ ] |
| `nova-lowend on` | [ ] | [ ] |

Automated: `./scripts/test.sh` (static), `./scripts/test.sh iso`, `./scripts/test.sh boot` (QEMU smoke).
