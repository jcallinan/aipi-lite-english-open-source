# 7. Problems hit and fixes

Everything that went wrong on the way, from a real run on Windows 11
(2026-11-26), in the order it happened. If you hit the same thing, this should
save you time.

| # | Symptom | Cause | Fix |
|---|---|---|---|
| 1 | `esptool` "is not recognized" | pip's `Scripts` folder is not on PATH | `.ps1` scripts fall back to `python -m esptool` |
| 2 | esptool warns `read_flash` is deprecated | esptool 5.x renamed commands to `read-flash` | Harmless; old names still work |
| 3 | `flash.ps1` says firmware file not found | `path\to\merged-binary.bin` in the docs is a placeholder | Pass the real path (unzip the release first) |
| 4 | Checksum looks wrong | First character lost when copying the hash | Compare the full 64 characters; `Get-FileHash` on the zip |
| 5 | Device is in Chinese after flashing | The v2.5.2 prebuilt is Chinese-only | Build with `--language en-US` ([04](04-english-firmware.md)) |
| 6 | ESP-IDF `install.sh` printed errors but its exit looked fine | `libusb-1.0-0` and `python3.12-venv` missing in WSL | `sudo apt update` then install the package list in [04](04-english-firmware.md). Trust the `All done!` line, not the exit code of a wrapping command |
| 7 | `apt install` gave many 404s | Stale package index | `sudo apt update` first |
| 8 | Phone asked for "username and password" | That was the setup page asking for *your* Wi-Fi credentials; the hotspot itself is open | Refresh the page; enter home Wi-Fi details |
| 9 | Server log shows `172.18.x.x` | Container-internal addresses | Ignore; use the host's LAN IP in config and on the device |
| 10 | Ollama unreachable from Docker | `localhost` inside a container is the container | Use `host.docker.internal:11434` |
| 11 | First reply took ~85 s (log: question 14:04:11, speech 14:05:36) | `qwen3:8b` at default 32k context is 10 GB, only 61% on an 8 GB GPU; plus Qwen3 reasoning | `qwen3-voice` variant with `num_ctx 4096` (100% GPU, 2.6 s warm) and `/no_think` in the prompt |
| 12 | Every reply after a pause is slow again | Ollama unloads idle models after 5 min; reload ~50 s | `OLLAMA_KEEP_ALIVE=24h`, restart Ollama |
| 13 | `docker` "not recognized" in a terminal opened before Docker Desktop was installed | That terminal's PATH predates the install (Docker is in the machine PATH) | Fully quit and reopen VS Code / the terminal, or run `C:\Program Files\Docker\Docker\resources\bin\docker.exe` |

## Confirmed working (2026-11-26)

The English build's "Hi ESP" wake word was recognised (server log: `listen`
message with `"text":"Hi,ESP"`), the device completed OTA and the websocket
handshake against the self-hosted server, Ollama produced a reply, Edge TTS
spoke it ("Hello. How can I assist you today?"). The device reports firmware
2.6.0 and four MCP tools (volume, brightness, theme, status).

Still open: web search, and tuning latency end to end.
