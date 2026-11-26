# Hardware notes

From upstream `main/boards/xorigin/aipi-lite/config.h`.

| Part | Detail |
|---|---|
| MCU | ESP32-S3, 16 MB flash, 8 MB PSRAM, USB-Serial/JTAG |
| Display | 128×128 SPI LCD: SCLK 16, MOSI 17, CS 15, DC 7, RST 18, backlight 3 |
| Audio | ES8311 codec: MCLK 6, WS 12, BCLK 14, DIN 13, DOUT 11; I2C SDA 5, SCL 4; amp enable 9 |
| LED | Addressable RGB on GPIO 46 |
| Buttons | Right ("boot") GPIO 42, left (power) GPIO 1 |
| Power | Control GPIO 10, charge detect GPIO 8, battery on ADC1 channel 1 |

Partition table (`partitions/v2/16m.csv`):

| Name | Offset | Size |
|---|---|---|
| nvs | 0x9000 | 0x4000 |
| otadata | 0xd000 | 0x2000 |
| phy_init | 0xf000 | 0x1000 |
| ota_0 | 0x20000 | 0x3f0000 |
| ota_1 | 0x410000 | 0x3f0000 |
| assets | 0x800000 | 8 MB |

Secure boot and flash encryption are reported as disabled on shipped units,
which is why the whole chip can be read and rewritten over USB.
