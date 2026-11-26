# 2. Run the server

Any always-on machine with Docker on the same LAN as the device. With cloud
speech-to-text and a cloud LLM there are no local models to download.

## Docker on Windows

```
scripts\install-docker.ps1 -CheckOnly   # report status, change nothing
scripts\install-docker.ps1              # install Docker Desktop (WSL2 backend) and verify
```

The script checks the Windows build and WSL2, installs Docker Desktop through
`winget` (you approve a UAC prompt), then checks `docker` and `docker compose`.
You may need to restart or sign out and in, then open Docker Desktop once and
accept its terms before the engine runs. Re-run the script to confirm.
macOS and Linux users: install Docker the usual way for your system.

## Keys you need

| For | Config key | Notes |
|---|---|---|
| LLM | `LLM.CloudLLM` | Any OpenAI-compatible endpoint. Must support tool calling. |
| Speech-to-text | `ASR.OpenaiASR` or `ASR.GroqASR` | |
| Web search | `plugins.web_search` | Tavily by default |
| Text-to-speech | none | Edge TTS needs no key |

## Start it

```
cd server
cp data/.config.yaml.example data/.config.yaml
# edit data/.config.yaml: replace every YOUR_* value
docker compose up -d
docker logs -f xiaozhi-esp32-server
```

`data/.config.yaml` is a set of overrides. The server merges it over the
`config.yaml` inside the image, so only the keys that differ are listed.

## Check it

From another device on the LAN, open:

```
http://YOUR_HOST_IP:8003/xiaozhi/ota/
```

It should return a short line of text (in Chinese) that includes the WebSocket
address the server will hand to devices. That address must show your LAN IP.
If it shows `127.0.0.1` or a container address, fix `server.websocket`.

## Notes

- Port 8000 is the voice WebSocket, 8003 is OTA/HTTP. Both must be reachable
  from the device. Do not expose either to the internet: auth is off by default.
- Reply language comes from `TTS.<selected>.language`. Leave it out and the
  assistant answers in Chinese.
- The system prompt template baked into the image contains some Chinese example
  phrases. If replies drift, copy upstream's `agent-base-prompt.txt`, edit it,
  and point `prompt_template` at your copy.
