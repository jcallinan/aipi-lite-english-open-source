#!/usr/bin/env bash
# Put the stock firmware back from a full-flash backup.
# Usage: scripts/restore.sh PORT backups/aipi-stock-YYYYMMDD-HHMMSS.bin
set -euo pipefail
PORT="${1:?usage: restore.sh PORT backup.bin}"
BIN="${2:?usage: restore.sh PORT backup.bin}"
SIZE=$(wc -c < "$BIN")
if [ "$SIZE" -ne 16777216 ]; then
  echo "Expected a 16 MB (16777216 byte) full-flash backup, got $SIZE bytes." >&2
  exit 1
fi
esptool --chip esp32s3 -p "$PORT" -b 921600 write_flash 0x0 "$BIN"
