#!/usr/bin/env bash
# NOVA Recovery - partition configuration checks for citrus.
# Checks every recovery fstab file (recovery.fstab and twrp.flags):
# - each by-name partition appears in the documented partition map
#   (docs/DEVICE_RESEARCH.md section 5.1),
# - never-wipe partitions are not marked wipeable or formattable, and in
#   twrp.flags they carry canbewiped=0 (.claude/rules/recovery-safety.md rule 3),
# - image flashing (flashimg) is only enabled on the allowed partitions
#   (recovery-safety.md rule 5).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DT="$ROOT/device/xiaomi/citrus"
mapfile -t FSTABS < <(find "$DT/recovery/root" \( -name 'twrp.flags' -o -name 'recovery.fstab' \) -type f 2>/dev/null | sort)
(( ${#FSTABS[@]} )) || { echo "FAIL no recovery fstab/twrp.flags under $DT/recovery/root"; exit 1; }
fail=0

# Partitions documented in DEVICE_RESEARCH.md section 5.1 (by-name).
KNOWN="boot recovery dtbo vbmeta vbmeta_system super cache metadata userdata persist misc cust modem bluetooth dsp modemst1 modemst2 fsc fsg"
# Must never be wiped from the UI.
PROTECTED="persist modemst1 modemst2 fsc fsg modem bluetooth dsp"
# Only these may be image-flash targets.
FLASHABLE="boot recovery dtbo vbmeta vbmeta_system"

for FSTAB in "${FSTABS[@]}"; do
  is_flags=0; [[ "$(basename "$FSTAB")" == "twrp.flags" ]] && is_flags=1
  while read -r line; do
    [[ "$line" =~ ^[[:space:]]*(#|$) ]] && continue
    for tok in $line; do
      [[ "$tok" == /dev/block/*by-name/* ]] || continue
      p="${tok##*/}"
      if [[ " $KNOWN " != *" $p "* ]]; then
        echo "FAIL $p is not in the documented citrus partition map: $line"; fail=1
      fi
      if [[ " $PROTECTED " == *" $p "* ]]; then
        if [[ "$line" =~ wipeingui|wipeduringfactoryreset|formattable ]]; then
          echo "FAIL protected partition $p is wipeable: $line"; fail=1
        fi
        if (( is_flags )) && [[ ! "$line" =~ canbewiped=0 ]]; then
          echo "FAIL protected partition $p lacks canbewiped=0: $line"; fail=1
        fi
      fi
      if [[ "$line" =~ flashimg && " $FLASHABLE " != *" $p "* ]]; then
        echo "FAIL $p must not be an image-flash target: $line"; fail=1
      fi
    done
  done < "$FSTAB"
done

(( fail )) || echo "PASS fstab partitions match documented map (${FSTABS[*]#"$ROOT/"})"
exit $fail
