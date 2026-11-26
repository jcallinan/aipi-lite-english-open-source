# 3. Point the device at the server

## Buttons (from upstream `aipi-lite.cc`)

| Button | Press | Action |
|---|---|---|
| Right (GPIO42) | Click | Start / stop a conversation |
| Right (GPIO42) | Click during startup, or long-press | Enter Wi-Fi setup mode |
| Left (GPIO1) | Long-press | Power off |

## Wi-Fi and server

1. After flashing, the device should start a Wi-Fi hotspot. If it does not,
   long-press the right button.
2. Join the hotspot from a phone or laptop. A setup page opens.
3. Enter your 2.4 GHz network name and password. The ESP32-S3 has no 5 GHz radio.
4. In **Custom OTA URL**, enter:

   ```
   http://YOUR_HOST_IP:8003/xiaozhi/ota/
   ```

   The trailing slash matters.
5. Save. The device reboots.

## Confirm

Watch `docker logs -f xiaozhi-esp32-server`. Shortly after the device boots you
should see an OTA request with the device's MAC, then a WebSocket connection.
Click the right button and talk.

## If it still talks to the cloud

Leaving Custom OTA URL blank falls back to the compiled default,
`api.tenclass.net`. A device that asks you for an activation code is on the
xiaozhi.me cloud, not your server.
