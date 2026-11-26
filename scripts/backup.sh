#!/usr/bin/env bash
# Dump the full 16 MB flash plus the factory NVS partition before flashing anything.
# Usage: scripts/backup.sh PORT      e.g. /dev/cu.usbmodem1101, /dev/ttyACM0, COM5
set -euo pipefail
PORT="${1:?usage: backup.sh PORT}"
OUT="$(cd "$(dirname "$0")/.." && pwd)/backups"
STAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

# Whole chip. This is the file you restore from.
esptool --chip esp32s3 -p "$PORT" -b 921600 read_flash 0x0 0x1000000 "$OUT/aipi-stock-$STAMP.bin"
# NVS only (0x9000, 16 KB): the device identity the vendor cloud checks.
esptool --chip esp32s3 -p "$PORT" read_flash 0x9000 0x4000 "$OUT/aipi-nvs-$STAMP.bin"

echo "Saved to $OUT. These files contain your Wi-Fi password in cleartext; keep them private."
