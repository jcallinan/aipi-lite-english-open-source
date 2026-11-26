# 4. Optional: English firmware from source

The v2.5.2 prebuilt only carries the Chinese wake word. Upstream `main` builds
English by default: `scripts/build.py` uses `en-US` and picks the "Hi ESP"
wake word for any non-Chinese locale.

```
git clone https://github.com/78/xiaozhi-esp32.git
cd xiaozhi-esp32
python scripts/build.py xorigin/aipi-lite --language en-US
```

Requirements, as of upstream `main` on 2026-11-26 (version 2.6.0):

- ESP-IDF 6.0.2 is the version `build.py` expects.
- `python scripts/build.py --list-wake-words` shows other wake-word models.

To bake in your server instead of typing it into the Wi-Fi page, set
`CONFIG_OTA_URL` (menuconfig: Xiaozhi Assistant → Default OTA URL).

Flash the result the same way as the prebuilt, after backing up.

Not yet built or tested here.
