# 4. English firmware from source

The v2.5.2 prebuilt is Chinese-only: Chinese on-device prompts and setup page,
and only the "Ni hao Xiaozhi" wake word. The server config changes the language
of the AI's *replies* but not any of that. To get English prompts and the
"Hi ESP" wake word you have to build from source.

Upstream `main` builds English by default: `scripts/build.py` uses `en-US` and
picks the "Hi ESP" wake word for any non-Chinese locale.

## Build environment

Upstream recommends Linux ("faster compilation and fewer driver issues"). On
Windows the least painful route is **WSL2 Ubuntu**: build there, then flash from
Windows with `scripts\flash.ps1`, since USB serial passthrough into WSL is not
needed.

Tested on: Windows 11, WSL2 Ubuntu 24.04, 20 cores, 15 GB RAM.

ESP-IDF requirement: upstream's README says minimum v6.0.1, recommended the
`release/v6.1` **branch** (not the `v6.1` tag, which has a Wi-Fi init bug on
ESP32-C3, upstream issue #2344). `build.py`'s own default is 6.0.2.

In WSL (Ubuntu needs `git wget flex bison gperf python3-venv python3-pip cmake
ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0 build-essential`;
`sudo apt install` anything missing):

```bash
mkdir -p ~/esp && cd ~/esp
git clone -b release/v6.1 --recursive --shallow-submodules --depth 1 https://github.com/espressif/esp-idf.git
cd esp-idf && ./install.sh esp32s3
. ./export.sh            # needed in every new shell

cd ~/esp
git clone https://github.com/78/xiaozhi-esp32.git
cd xiaozhi-esp32
```

## Build

```bash
python3 scripts/build.py xorigin/aipi-lite --language en-US
```

The first run downloads managed components (including esp-sr, which holds the
wake-word models), so it needs network access.
`python3 scripts/build.py --list-wake-words` lists other models, but only works
after that first `idf.py reconfigure` has populated `managed_components`.

To bake in your server instead of typing it into the Wi-Fi page, set
`CONFIG_OTA_URL` (menuconfig: Xiaozhi Assistant -> Default OTA URL).

The merged image ends up in `build/` (and a zip in `releases/`); the exact path
is confirmed in the Results section below.

## Flash from Windows

Copy the merged image out of WSL and flash it with the usual script, after a
backup:

```powershell
copy \\wsl$\Ubuntu-24.04\home\<you>\esp\xiaozhi-esp32\build\merged-binary.bin $env:TEMP\aipi-en.bin
scripts\flash.ps1 COM3 $env:TEMP\aipi-en.bin
```

## Results

Source revision used: upstream `main` at `9f0dafb` (version 2.6.0), 2026-11-26.

**Built successfully** (2026-11-26) with ESP-IDF v6.1.1 in WSL2 Ubuntu 24.04.
The command above needed no flags beyond `--language en-US`. The build summary
reported:

- board `xorigin-aipi-lite`, target `esp32s3`, language `en-US`, wake word `wn9_hiesp`
- sdkconfig: `CONFIG_LANGUAGE_EN_US=y`, `CONFIG_SR_WN_WN9_HIESP=y`, AFE wake word on
- output: `build/merged-binary.bin`, 8,986,865 bytes (about the same size as the
  v2.5.2 prebuilt), SHA-256
  `5f39562c30af8ae95ea6e74ef93687f87ff88de4e1c34709e4636176d026565e`

(`build.py` did not create a `releases/` folder; use `build/merged-binary.bin`.)

Setup problems hit on a fresh WSL Ubuntu, in case you hit them too:

- `install.sh` printed errors and left no Python environment because
  `python3.12-venv` and `libusb-1.0-0` were missing. Its exit status and the
  `All done!` line are the only reliable success signals.
- `apt install` returned 404s until `sudo apt update` was run.

Flashing and on-device behaviour (English prompts, "Hi ESP" wake word) are not
yet tested.
