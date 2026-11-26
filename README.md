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
| English server config | Server runs in Docker on Windows 11 with Ollama (`qwen3:8b`), Groq Whisper and Edge TTS; OTA endpoint answers with the LAN websocket address. First round trip confirmed: "Hi ESP" wake word, reply, TTS (slow until Ollama context was cut, see [fixes](docs/07-problems-and-fixes.md)) |
| English firmware build | Builds cleanly (WSL2 Ubuntu 24.04, ESP-IDF 6.1.1, `--language en-US`, "Hi ESP") and flashed ([guide](docs/04-english-firmware.md)). "Hi ESP" wake word confirmed on device |
| Dashboard (`dashboard/`) | Local status page, orange to match the device. API tested; refine log parsing once real conversations exist ([guide](docs/06-dashboard.md)) |

Update this table as each step is proven on real hardware.

## Steps

1. [Back up and flash the firmware](docs/01-flash-firmware.md)
2. [Run the server](docs/02-server-setup.md)
3. [Point the device at the server](docs/03-device-setup.md)
4. [Build English firmware from source](docs/04-english-firmware.md) (the point of this repo: the prebuilt is Chinese-only)
5. Optional: [status dashboard](docs/06-dashboard.md)

Reference: [hardware notes](docs/hardware.md), [prior art and gotchas](docs/05-prior-art-and-gotchas.md), [problems hit and fixes](docs/07-problems-and-fixes.md)

Windows is a first-class path: `.ps1` versions of every script, Docker Desktop
installer script, and a WSL2 firmware build. macOS/Linux use the `.sh` scripts.

## What "English" takes

| Layer | Upstream default | Change |
|---|---|---|
| Reply language | Chinese | `TTS.<selected>.language: "English"` in the server config |
| Voice | `zh-CN-XiaoxiaoNeural` | An `en-US` Edge voice |
| Persona prompt | Chinese character | English prompt |
| Web search | `metaso` | `tavily` (or serply / outcrawl / specstream) |
| Weather and news plugins | China-oriented sources | Disabled |
| LLM | `ChatGLM` | Local Ollama (`qwen3:8b`) or any OpenAI-compatible endpoint |
| Speech-to-text | Local FunASR/SenseVoice | Groq-hosted Whisper (cloud, free tier) or OpenAI |
| On-device prompts and setup page | Chinese | Only fixed by building firmware with `--language en-US` |
| Wake word (v2.5.2 prebuilt) | "Ni hao Xiaozhi" | Rebuild with `--language en-US` for "Hi ESP", or use the button |

## Safety

- Back up before flashing. Flashing a merged image overwrites the NVS partition
  that identifies the device to the vendor cloud.
- Backups contain your Wi-Fi password in cleartext. `.gitignore` excludes
  `*.bin` and the real `.config.yaml` (it holds your API keys); keep it that way.
  Also ignored: `firmware-out/` and `device-references/` (your own photos/video).
- Before publishing a fork, scan for keys and your LAN IP:
  `git grep -nE "gsk_|tvly-|sk-|192\.168\."` should only hit docs placeholders.

## Credits

All the real work is upstream: 78/xiaozhi-esp32 and xinnan-tech/xiaozhi-esp32-server.
Hardware notes draw on Robert Lipe's AIPI-Lite teardown posts.
[Heretikio/aipi-lite-selfhost](https://github.com/Heretikio/aipi-lite-selfhost)
did similar work earlier with a fully local server stack; see
[prior art](docs/05-prior-art-and-gotchas.md).
