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
| Backup script (`backup.sh` / `backup.ps1`) | `backup.ps1` run on Windows 11 against a real device: 16 MB flash + NVS dumped OK (2026-11-26) |
| Docker install script (`install-docker.ps1`) | `-CheckOnly` run on Windows 11; install path not yet run |
| Flash / restore scripts | Written, `restore` not yet exercised |
| Official prebuilt firmware (v2.5.2) | Checksum verified, flashed, boots. Chinese-only prompts and wake word, as expected |
| English server config | Checked against upstream `config.yaml` keys, not yet run |
| English firmware build | Builds cleanly (WSL2 Ubuntu 24.04, ESP-IDF 6.1.1, `--language en-US`, "Hi ESP"); not yet flashed ([guide](docs/04-english-firmware.md)) |

Update this table as each step is proven on real hardware.

## Steps

1. [Back up and flash the firmware](docs/01-flash-firmware.md)
2. [Run the server](docs/02-server-setup.md)
3. [Point the device at the server](docs/03-device-setup.md)
4. Optional: [build English firmware from source](docs/04-english-firmware.md)

Reference: [hardware notes](docs/hardware.md), [prior art and gotchas](docs/05-prior-art-and-gotchas.md)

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
[Heretikio/aipi-lite-selfhost](https://github.com/Heretikio/aipi-lite-selfhost)
did similar work earlier with a fully local server stack; see
[prior art](docs/05-prior-art-and-gotchas.md).
