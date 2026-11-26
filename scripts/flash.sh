#!/usr/bin/env bash
# Write a merged XiaoZhi image at offset 0. This overwrites the stock firmware and NVS.
# Usage: scripts/flash.sh PORT path/to/merged-binary.bin
set -euo pipefail
PORT="${1:?usage: flash.sh PORT merged-binary.bin}"
BIN="${2:?usage: flash.sh PORT merged-binary.bin}"
BACKUPS="$(cd "$(dirname "$0")/.." && pwd)/backups"

if ! ls "$BACKUPS"/aipi-stock-*.bin >/dev/null 2>&1; then
  echo "No backup found in $BACKUPS. Run scripts/backup.sh first." >&2
  exit 1
fi
esptool --chip esp32s3 -p "$PORT" -b 921600 write_flash 0x0 "$BIN"
