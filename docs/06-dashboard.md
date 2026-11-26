# 6. Status dashboard (optional)

A small local web page, styled after the device (orange case, black "LCD"
panels with a white keyline). It uses only the Python standard library, so there
is nothing to install.

```
python dashboard/server.py
```

Open http://127.0.0.1:8080. Options: `--port N`, `--host 0.0.0.0` (visible to
your LAN with **no authentication**; leave it on the default `127.0.0.1` unless
you mean it).

## What it shows

| Panel | Source |
|---|---|
| Server | `docker inspect` on the `xiaozhi-esp32-server` container: running or not, uptime |
| Device endpoint | A request to `http://127.0.0.1:8003/xiaozhi/ota/`; shows the websocket address the device is given and the response time |
| Ollama | `http://127.0.0.1:11434/api/tags`: whether it is up and which models are pulled |
| Last device activity | Latest log line that looks like a device connection |
| Server log | `docker logs --tail 120`, filterable to conversation/device lines or warnings/errors; refreshes every 3 s |

It never reads `server/data/.config.yaml`, so API keys are not exposed. The log
panel shows whatever the server logs, so do not point it at a shared network
without thinking about that.

## Status

Written and the `/api/status` endpoint was tested against the running server on
2026-11-26. The device-activity and conversation filters are keyword heuristics
because the upstream log is mostly Chinese and no device conversation had been
captured yet. Adjust the `CONV` regex in `dashboard/index.html` once you see real
lines. Not yet checked visually on a phone.

## Design notes

Colours come from photos of the device and the vendor render: case orange
`#f58220`, black screen, white keyline and rounded pill slots. Change the CSS
variables at the top of `dashboard/index.html` to restyle.
