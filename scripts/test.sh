#!/usr/bin/env bash
# Usage:
#   test.sh            static checks (scripts, XML, required files, package lists)
#   test.sh iso        validate dist/*.iso
#   test.sh boot       boot the ISO headless in QEMU for 90s (smoke test only)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
fail=0
ok()  { echo "  ok   $*"; }
bad() { echo "  FAIL $*"; fail=1; }

static() {
  echo "[static] required files"
  for f in README.md LICENSE VERSION scripts/build.sh scripts/create-iso.sh \
           scripts/install-dependencies.sh system/live-build/config/package-lists/nova.list.chroot \
           system/live-build/config/hooks/normal/0100-nova-setup.hook.chroot; do
    [[ -s $f ]] && ok "$f" || bad "missing/empty: $f"
  done

  echo "[static] bash syntax"
  while IFS= read -r f; do
    bash -n "$f" && ok "$f" || bad "syntax: $f"
  done < <(find scripts system -type f \( -name '*.sh' -o -name '*.hook.chroot' -o -name 'nova-*' \) -path '*' ! -name '*.list*' ! -name '*.xml' ! -name '*.desktop' ! -name '*.md' ! -name '*.conf')

  if command -v shellcheck >/dev/null; then
    echo "[static] shellcheck"
    shellcheck -S warning scripts/*.sh && ok "shellcheck" || bad "shellcheck"
  else echo "  skip shellcheck (not installed)"; fi

  if command -v xmllint >/dev/null; then
    echo "[static] XML"
    while IFS= read -r f; do xmllint --noout "$f" && ok "$f" || bad "xml: $f"; done \
      < <(find system -name '*.xml')
  else echo "  skip xmllint (not installed)"; fi

  echo "[static] package list sanity"
  dups=$(grep -vE '^\s*(#|$)' system/live-build/config/package-lists/nova.list.chroot | sort | uniq -d)
  [[ -z $dups ]] && ok "no duplicate packages" || bad "duplicates: $dups"

  echo "[static] no secrets"
  if grep -rIlE '(BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|ghp_[A-Za-z0-9]{30,})' --exclude-dir=.git . >/dev/null 2>&1; then
    bad "possible secret committed"; else ok "none found"; fi
}

iso() {
  echo "[iso] validate"
  shopt -s nullglob; isos=(dist/*.iso); shopt -u nullglob
  [[ ${#isos[@]} -gt 0 ]] || { bad "no ISO in dist/"; return; }
  for i in "${isos[@]}"; do
    file "$i" | grep -qi 'ISO 9660' && ok "$i is ISO 9660" || bad "$i not ISO"
    [[ -f "$i.sha256" ]] && (cd dist && sha256sum -c "$(basename "$i").sha256" >/dev/null) && ok "checksum" || bad "checksum"
    xorriso -indev "$i" -report_el_torito as_mkisofs 2>/dev/null | grep -q 'efi' && ok "UEFI boot image present" || bad "no UEFI image"
    xorriso -indev "$i" -report_el_torito as_mkisofs 2>/dev/null | grep -qiE 'isolinux|boot-load-size' && ok "BIOS boot image present" || bad "no BIOS image"
  done
}

boot() {
  command -v qemu-system-x86_64 >/dev/null || { bad "qemu not installed"; return; }
  i=$(ls -1 dist/*.iso | head -n1)
  echo "[boot] QEMU smoke test (90s, headless) - NOT a replacement for VirtualBox/VMware testing"
  timeout 90 qemu-system-x86_64 -m 2048 -smp 2 -cdrom "$i" -boot d -display none -serial stdio 2>&1 | tail -n 20 || true
  echo "  (manual check required: boot in a VM and follow docs/TESTING.md)"
}

case "${1:-static}" in
  static) static ;; iso) iso ;; boot) boot ;;
  *) echo "usage: $0 [static|iso|boot]"; exit 2 ;;
esac
[[ $fail -eq 0 ]] && echo "RESULT: PASS" || { echo "RESULT: FAIL"; exit 1; }
