# 1. Back up and flash

You need a computer with Python 3, a USB-C **data** cable, and esptool:

```
pip install esptool
```

Find the serial port: `COMx` on Windows (Device Manager), `/dev/cu.usbmodem*`
on macOS, `/dev/ttyACM*` on Linux. The ESP32-S3 here runs in USB-Serial/JTAG
mode, so esptool should reset it into the bootloader over USB with no button
presses. If it cannot connect, record the error in this file before trying
anything else.

## Back up

```
scripts/backup.sh PORT          # macOS / Linux / Git Bash
scripts\backup.ps1 COM5         # Windows PowerShell
```

If PowerShell blocks the script, run it as
`powershell -ExecutionPolicy Bypass -File scripts\backup.ps1 COM5`.

Or by hand (works in PowerShell too):

```
esptool --chip esp32s3 -p PORT -b 921600 read_flash 0x0 0x1000000 aipi-stock.bin
esptool --chip esp32s3 -p PORT read_flash 0x9000 0x4000 aipi-nvs.bin
```

Windows notes (verified 2026-11-26, Windows 11, Python 3.14, esptool 5.7.0):

- If `esptool` is "not recognized", pip's `Scripts` folder is not on PATH. The
  `.ps1` scripts fall back to `python -m esptool` automatically.
- The chip showed up as ESP32-S3 (QFN56, rev v0.2, 8 MB PSRAM, 16 MB flash) in
  USB-Serial/JTAG mode on `COM3`. No button presses were needed; esptool reset
  it into the bootloader itself.
- esptool 5.x prints a warning that `read_flash` is deprecated in favour of
  `read-flash`. The old name still works.
- A full read took about 77 s at 921600 baud.

The first file is the whole 16 MB chip and must be exactly 16,777,216 bytes.
The second is the NVS partition (`0x9000`, 16 KB), which upstream's board README
says holds the device identity the vendor cloud checks.

## Get the firmware

Official prebuilt, release v2.5.2:

- https://github.com/78/xiaozhi-esp32/releases/download/v2.5.2/v2.5.2_xorigin-aipi-lite.zip
- SHA-256: `31353522bd461acec7d5bf1b5cb151fff16c4087034336f12286c0ac29656afd`
  (matches the release's `SHA256SUMS` as of 2026-11-26)

The zip contains one file, `merged-binary.bin` (8,986,765 bytes).

What is in that build:

- Default server is `api.tenclass.net/xiaozhi/ota/` (the xiaozhi.me cloud).
- The Wi-Fi setup page has a **Custom OTA URL** field, so it can be repointed
  at your own server without recompiling.
- The only wake-word model is `wn9_nihaoxiaozhi_tts` ("Ni hao Xiaozhi"). For an
  English wake word, see [04-english-firmware.md](04-english-firmware.md). The
  button works either way.

## Flash

```
scripts/flash.sh PORT path/to/merged-binary.bin
scripts\flash.ps1 COM5 path\to\merged-binary.bin     # Windows
```

Or by hand:

```
esptool --chip esp32s3 -p PORT -b 921600 write_flash 0x0 merged-binary.bin
```

## Restore stock

```
scripts/restore.sh PORT backups/aipi-stock-YYYYMMDD-HHMMSS.bin
scripts\restore.ps1 COM5 backups\aipi-stock-YYYYMMDD-HHMMSS.bin     # Windows
```
