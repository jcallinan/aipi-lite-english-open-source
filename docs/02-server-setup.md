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
| LLM | `LLM.OllamaLLM` (local) or `LLM.CloudLLM` | Any OpenAI-compatible endpoint. Must support tool calling. |
| Speech-to-text | `ASR.GroqASR` (default) or `ASR.OpenaiASR` | Ollama cannot transcribe speech. Groq has a free Whisper tier (console.groq.com) |
| Web search | `plugins.web_search` | Tavily by default |
| Text-to-speech | none | Edge TTS needs no key |

## Local LLM with Ollama

Verified 2026-11-26 on Windows 11 (RTX 4060 laptop, 32 GB RAM):

```
ollama pull qwen3:8b        # about 5 GB; supports tool calling
ollama create qwen3-voice -f server/ollama/Modelfile.voice
```

**Do not skip the second command on an 8 GB GPU.** Ollama's default 32k context
makes `qwen3:8b` load at 10 GB; on an RTX 4060 laptop (8 GB) that ran 39% CPU /
61% GPU and a "hi" took about 90 s. The `qwen3-voice` variant caps context at
4096 tokens: 5.6 GB, 100% GPU, and a warm reply took 2.6 s. Check with
`ollama ps`. The config uses `qwen3-voice`.

The example config points `OllamaLLM` at `http://host.docker.internal:11434/v1`
with `type: openai`. Two reasons: inside the container `localhost` is the
container itself, and the `openai` type keeps tool calling working for the
`function_call` intent (web search). We confirmed from inside the container that
it can list Ollama's models. Notes:

- Small local models pick tools less reliably than cloud models; web search may
  be hit-and-miss.
- Qwen3 "thinks" before answering, which costs seconds and tokens. The example
  prompt ends with `/no_think`, which cut a test reply from 13.4 s to 4.6 s.
  Ollama also accepts `"reasoning_effort": "none"` (2.6 s), but the server does
  not send it. If it is still slow, try a non-thinking model such as
  `qwen2.5:7b-instruct`.
- Ollama unloads an idle model after 5 minutes, and the next request pays a
  model-load of about 50 s. Set `OLLAMA_KEEP_ALIVE=24h` (user environment
  variable) and restart Ollama.
- The laptop must stay on and on the same Wi-Fi as the device. Give it a DHCP
  reservation in your router, because the websocket address in the config is its
  LAN IP.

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

Verified output: `OTA接口运行正常，向设备发送的websocket地址是：ws://<LAN-IP>:8000/xiaozhi/v1/`.
The `172.18.x.x` addresses printed in the server's own startup log are
container-internal and expected; ignore them.

The first `docker compose up -d` pulls a large image and can take several
minutes.

## Notes

- Port 8000 is the voice WebSocket, 8003 is OTA/HTTP. Both must be reachable
  from the device. Do not expose either to the internet: auth is off by default.
- Reply language comes from `TTS.<selected>.language`. Leave it out and the
  assistant answers in Chinese.
- The system prompt template baked into the image contains some Chinese example
  phrases. If replies drift, copy upstream's `agent-base-prompt.txt`, edit it,
  and point `prompt_template` at your copy.
