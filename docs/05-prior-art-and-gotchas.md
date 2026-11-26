# 5. Prior art and gotchas

Collected 2026-11-26 by web search. **Nothing here was verified by the author on
hardware** unless it says so; treat it as leads. Items marked (snippet) were seen
only in search-result snippets, not on the page itself.

## Others who have done this

- **[Heretikio/aipi-lite-selfhost](https://github.com/Heretikio/aipi-lite-selfhost)**
  (MIT) and its [blog post](https://heretik.io/aipi-lite-local-voice-assistant/)
  cover almost the same ground: English xiaozhi firmware with the "Hi ESP" wake
  word plus a Docker server. They chose a fully local stack (Silero VAD,
  Sherpa-ONNX SenseVoice ASR, Piper TTS via openedai-speech, CPU only, about 2 s
  added per turn) with a user-supplied OpenAI-compatible LLM. Their
  [firmware README](https://github.com/Heretikio/aipi-lite-selfhost/blob/main/firmware/README.md)
  uses an older ESP-IDF (5.5.x) and hand-edited `sdkconfig` files. This repo
  differs by using upstream's current `build.py --language en-US` flow, ESP-IDF
  6.1, Edge TTS plus a cloud LLM and web search, Windows scripts, and
  backup/restore tooling. Read theirs too.
- **[Robert Lipe, AIPI-Lite Teardown Part 1](https://robertlipe.com/449-2/)**:
  hardware, pin table from boot logs, vendor firmware details. Part 2 was never
  published.
- Other AIPI-Lite projects, none xiaozhi-based:
  [AIPI-Lite-ESPHome](https://github.com/sticks918/AIPI-Lite-ESPHome),
  [AIPI-Screen](https://github.com/DaveMath/AIPI-Screen) (pin map),
  [bcarroll/aipi-lite](https://github.com/bcarroll/aipi-lite) (MicroPython).
- No Reddit, Hackaday, Hackster or YouTube coverage was found, and no upstream
  xiaozhi-esp32 issue specific to AIPI-Lite (issues were not searched directly).

## Gotchas

Firmware:

- `scripts/build.py` defaults to `--language en-US`. `--wake-word` accepts an
  ESP-SR model name, `hiesp`, `nihaoxiaozhi` or `disabled`; English builds
  default to "Hi ESP". Source: upstream `docs/custom-board.md`.
- Use ESP-IDF branch `release/v6.1`, not the `v6.1` tag (upstream #2344). After
  switching SDK revisions: `git submodule update --init --recursive`, re-source
  `export.sh`, `idf.py fullclean`.
- `build.py` once failed on Windows with `WinError 193` (upstream #2242, fixed in
  PR #2211). This repo builds in WSL, which avoids it.
- A compiled-in OTA URL is only a default. A URL saved on the device through the
  Wi-Fi setup page overrides it (Heretik; the `CONFIG_OTA_URL` Kconfig itself is
  not documented upstream, check `main/Kconfig.projbuild`).
- Verify the cutover both ways: the device serial log shows OTA going to your
  server (and nothing to the vendor), and the server log shows the device
  connecting. A device asking for an activation code is still on the cloud.
- Secure boot and flash encryption are off on this device (Lipe), so flash is
  readable and writable over USB, and dumps contain Wi-Fi credentials in
  plaintext.
- Hardware tip from other projects (snippet-level): if esptool cannot connect,
  the BOOT button is at the bottom-right corner of the module, under the back
  screws. Not needed on the author's unit.

Server:

- OTA is `http://<LAN-IP>:8003/xiaozhi/ota/` (trailing slash); WebSocket is
  `ws://<LAN-IP>:8000/xiaozhi/v1/`. Do not mix the ports up.
- Under Docker, the IPs printed in the server's logs are container addresses.
  Use your PC's LAN IP for anything you give the device.
- Server-only Docker needs `models/SenseVoiceSmall/model.pt` downloaded by hand
  and config in `data/.config.yaml`. The default LLM is ChatGLM; change it.
- ASR can return Chinese-biased text for English speech. A per-engine language
  key may exist (`ASR.FunASR.language`, snippet only); check upstream
  `config.yaml`.
- Edge TTS with an `en-*` voice reportedly returns empty audio if the reply text
  is not English (snippet only), so the persona prompt must force English.
- Test with the server's browser test client before blaming the device.
- Upstream warns the server has not passed a network security assessment; keep
  it on your LAN.

## Hardware discrepancies

Sources disagree on GPIO1 (battery read vs power key vs left button), GPIO2
(battery ADC) and GPIO10 (power latch). The upstream board file is the
reference for the firmware this repo builds; see [hardware.md](hardware.md).
