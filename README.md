# AIPI-Lite, in English, on your own server

Notes, scripts and config for taking a XORIGIN **AIPI-Lite** (the orange ESP32-S3
voice gadget from aipi.com) off the vendor cloud:

- **Firmware:** open-source [xiaozhi-esp32](https://github.com/78/xiaozhi-esp32), which has an official `xorigin/aipi-lite` board.
- **Server:** self-hosted [xiaozhi-esp32-server](https://github.com/xinnan-tech/xiaozhi-esp32-server) in Docker, configured for English, a cloud LLM of your choice, and web search.

This repo holds no firmware binaries and no upstream code. It only holds the
steps and the overrides that differ from upstream defaults.

## Status

| Part | State |
|---|---|
| Backup / flash / restore scripts | Written, not yet run against a device |
| Official prebuilt firmware (v2.5.2) | Checksum verified, contents inspected, not yet flashed |
| English server config | Checked against upstream `config.yaml` keys, not yet run |
| English firmware build | Command documented from upstream, not yet built |

Update this table as each step is proven on real hardware.

## Steps

1. [Back up and flash the firmware](docs/01-flash-firmware.md)
2. [Run the server](docs/02-server-setup.md)
3. [Point the device at the server](docs/03-device-setup.md)
4. Optional: [build English firmware from source](docs/04-english-firmware.md)

Reference: [hardware notes](docs/hardware.md)

## What "English" takes

| Layer | Upstream default | Change |
|---|---|---|
| Reply language | Chinese | `TTS.<selected>.language: "English"` in the server config |
| Voice | `zh-CN-XiaoxiaoNeural` | An `en-US` Edge voice |
| Persona prompt | Chinese character | English prompt |
| Web search | `metaso` | `tavily` (or serply / outcrawl / specstream) |
| Weather and news plugins | China-oriented sources | Disabled |
| Wake word (v2.5.2 prebuilt) | "Ni hao Xiaozhi" | Rebuild with `--language en-US` for "Hi ESP", or use the button |

## Safety

- Back up before flashing. Flashing a merged image overwrites the NVS partition
  that identifies the device to the vendor cloud.
- Backups contain your Wi-Fi password in cleartext. `.gitignore` excludes
  `*.bin` and the real `.config.yaml`; keep it that way.

## Credits

All the real work is upstream: 78/xiaozhi-esp32 and xinnan-tech/xiaozhi-esp32-server.
Hardware notes draw on Robert Lipe's AIPI-Lite teardown posts.
