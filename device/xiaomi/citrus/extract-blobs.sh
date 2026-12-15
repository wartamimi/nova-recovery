#!/usr/bin/env bash
# NOVA Recovery - stage proprietary recovery files for citrus.
#
# Copies the files listed in proprietary-files.txt from a vendor folder of the
# owner's OWN firmware into device/xiaomi/citrus/blobs/recovery/root/ (git-
# ignored). Only reads the source folder. It never connects to a phone.
#
# How to get a vendor folder (read-only, on the build host):
#   - From the official fastboot ROM: images/super.img -> simg2img -> lpunpack
#     -> vendor.img, then mount it read-only (or extract it with 7z/debugfs).
#   - From a running phone: `adb pull /vendor <dir>` (read-only, needs the
#     owner's go-ahead to touch the phone).
#
# Usage: device/xiaomi/citrus/extract-blobs.sh <path-to-vendor-root> [--clean]
set -euo pipefail
DT="$(cd "$(dirname "$0")" && pwd)"
LIST="$DT/proprietary-files.txt"
OUT="$DT/blobs/recovery/root"
SRC="${1:-}"
[[ -n "$SRC" && -d "$SRC" ]] || { echo "Usage: $0 <path-to-vendor-root> [--clean]" >&2; exit 2; }
SRC="$(cd "$SRC" && pwd)"
[[ -f "$SRC/build.prop" || -d "$SRC/etc" ]] || { echo "$SRC does not look like a vendor root (no build.prop or etc/)." >&2; exit 2; }

if [[ "${2:-}" == "--clean" ]]; then rm -rf "$DT/blobs"; fi
mkdir -p "$OUT"

missing=0; copied=0; skipped=0
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%#*}"; line="${line//[[:space:]]/}"
  [[ -z "$line" ]] && continue
  optional=0
  if [[ "$line" == \?* ]]; then optional=1; line="${line#\?}"; fi
  src="${line%%:*}"
  if [[ "$line" == *:* ]]; then dst="${line#*:}"; else dst="vendor/$src"; fi
  if [[ -f "$SRC/$src" ]]; then
    install -D -m 0644 "$SRC/$src" "$OUT/$dst"
    case "$dst" in */bin/*) chmod 0755 "$OUT/$dst";; esac
    copied=$((copied+1))
  elif (( optional )); then
    echo "skip (optional, not found): $src"; skipped=$((skipped+1))
  else
    echo "MISSING (required): $src" >&2; missing=$((missing+1))
  fi
done < "$LIST"

# Provenance: which firmware the blobs came from, and their hashes.
{
  echo "# Extracted $(date -u +%Y-%m-%dT%H:%M:%SZ) from $SRC"
  grep -E '^ro\.vendor\.build\.(fingerprint|version\.incremental|security_patch)=' "$SRC/build.prop" 2>/dev/null || true
  (cd "$OUT" && find . -type f -print0 | sort -z | xargs -0 sha256sum)
} > "$DT/blobs/SOURCE.txt"

echo "copied=$copied optional_skipped=$skipped missing_required=$missing"
echo "Provenance written to $DT/blobs/SOURCE.txt (do not commit blobs/)."
if (( missing )); then
  echo "Required files are missing. The build will work, but /data decryption will not." >&2
  exit 1
fi
