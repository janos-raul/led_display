# LED Display

An Android app and AVR firmware for a 64x16 pixel LED matrix display, controlled over Bluetooth.

- **`app/`**: Android app in Kotlin, Android 7 or newer. It connects over BLE or classic Bluetooth (SPP).
- **`firmware/`**: ATmega1284P firmware in AVR assembly.
- **`hardware/`**: schematics, KiCad and Gerber files, and the parts list.

**[Get the Android app on Google Play](https://play.google.com/store/apps/details?id=appinventor.ai_janos_szabo.LED_MATRIX_BLE)**

[![Static text and heart on line 1, emojis scrolling on line 2](docs/images/emojis.jpg)](docs/DEMO.md)

**[See it in action: pictures of the real display](docs/DEMO.md)**

## Supported display

The firmware works with **16 LED modules in 2 rows of 8**.

| | |
|---|---|
| Module | 8x8 LED matrix with a MAX72xx type driver |
| Layout | 2 rows x 8 modules = 64 x 16 pixels |
| Small text | 2 lines of 8 characters (8x8 font), with 8 emojis |
| Large text | 1 line of 4 characters (16x16 font), with 8 emojis |
| Controller | ATmega1284P with a 20 MHz crystal |
| Bluetooth | Serial module on UART1 at 115200 baud; BLE modules must use service FFE0, characteristic FFE1 |

Longer texts scroll, up to about 200 characters.

Display pins: data PA0, clock PA1, row 1 select PA3, row 2 select PA5. The firmware drives these signals **inverted**, so the board needs inverting drivers between the controller and the modules.

## Hardware

The display is built from one controller board and four LED boards, two for each row. **[Schematics, KiCad files, Gerber files and parts list](hardware/README.md)**

### Controller board

![Controller board with ATmega1284P and connectors for 22 lines](docs/images/board-controller.png)

- ATmega1284P with a 20 MHz crystal, and a connector for the ISP programmer
- Connectors for the Bluetooth module, a GPS module (time and date) and a DS18B20 temperature sensor
- Three ULN2803A, which are the inverting drivers mentioned above
- Connectors for up to 22 lines. This firmware uses two: **LINE-2** for row 1 and **LINE-4** for row 2
- A 12 V / 1 A mains power module, for the controller board only

> **Warning:** the J5 connector and the power module in the corner of the board carry mains voltage. Unplug it before touching the board.

### LED board

![LED board, front: driver chips and places for four 8x8 matrices](docs/images/board-module-front.png)

![LED board, back: two voltage regulators and capacitors](docs/images/board-module-back.png)

- Four 2088AS 8x8 LED matrices, each with its own MAX7219 driver
- Powered with 12 V. Two L7805 regulators make the 5 V, one for every two matrices

### Connecting the boards

| Controller LINE connector | LED board J1 |
|---|---|
| DO (data) | DIN |
| CLK (clock) | CLK |
| EN (select) | EN |
| GND | GND, next to EN |

The names are printed on the boards. Follow them and not the pin numbers, which differ between the two versions of the controller board.

J1 is the input of an LED board and J2 the output. Connect J2 of the first board in a row to J1 of the second, signal by signal; this also passes on the 12 V.

The LED boards need their own 12 V supply on J1, at 12V and the GND next to it. The complete 64x16 display takes up to 65 W at the highest brightness.

The same boards are also used in a larger display, [dot_matrix-128x48](https://github.com/janos-raul/dot_matrix-128x48).

## Ready-made firmware

Download `led_display_64x16.hex` and `led_display_64x16.eep` from [Releases](https://github.com/janos-raul/led_display/releases) and program both with an ISP programmer. For example, with a USBasp:

```
avrdude -c usbasp -p m1284p -U flash:w:led_display_64x16.hex:i -U eeprom:w:led_display_64x16.eep:i
```

On a new chip, set the fuses once:

```
avrdude -c usbasp -p m1284p -U lfuse:w:0xE7:m -U hfuse:w:0xD1:m -U efuse:w:0xFC:m
```

| Fuse | Value | Meaning |
|---|---|---|
| Low | `0xE7` | External full swing crystal, no clock division |
| High | `0xD1` | JTAG off, ISP on, EEPROM kept on chip erase, no bootloader |
| Extended | `0xFC` | Brown-out reset at 4.3 V |

The 20 MHz crystal must be connected: with these fuses the chip does not run, and cannot be programmed again, without it.

Writing the EEPROM replaces the texts and settings saved on the display.

This build uses the default unlock code: send `psw0000` once to turn off the demo message described below.

## Building the firmware

1. Open `firmware/dot_matrix-64x16/dot_matrix-64x16-com_0.atsln` in Microchip Studio (Atmel Studio 7).
2. Set your own 4 character unlock code, `PSW_1` to `PSW_4`, in `reg_def.inc`. The published code is only the placeholder `0000`.
3. Build, then program both the flash (`.hex`) and the EEPROM (`.eep`).

After 744 hours of running (31 days), the firmware starts showing a demo message. Send `psw` followed by your unlock code to turn it off.

## Building the app

Needs JDK 17 and the Android SDK.

```
./gradlew assembleDebug        # app/build/outputs/apk/debug/app-debug.apk
./gradlew testDebugUnitTest    # unit tests
```

For a signed release, copy `keystore.properties.example` to `keystore.properties`, fill it in, and run `./gradlew bundleRelease`.

## Commands

The display can also be controlled from any Bluetooth serial terminal. Every command ends with CR LF (`0D 0A`), and the whole command may be at most 225 bytes.

| Command | Action |
|---|---|
| `?` | Display info |
| `x` | Clear the display |
| `t` | Display test, about 50 seconds; any other command ends it |
| `v` | Visualization (firmware 2.0): moving lines and waves, taking turns. Send it again for the other effect. It ends with `x`, `t`, `?` or any `ln` command |
| `r` | Reset |
| `y` | Read the brightness |
| `i=NN` | Set the brightness, 00 to 14 |
| `qHHmmss,ddMMyy` | Set time and date |
| `s` / `w` | Summer / winter time |
| `ln1,o` | Line 1 clock. Also `d` date, `c` temperature, `e` effect on/off, `i` invert on/off; `ln2` for line 2. With large text, `e` and `i` switch both lines |
| `ln1,t,text` | Static text on `ln1`, `ln2` or `lnu` (both lines, large text) |
| `ln1,l,SS,text` | Scroll left (`l`) or right (`r`), speed SS from 01 to 99 |
| `p1E,DD,SS,text` | Enable program 1 to 4, duration DD from 01 to 14, speed SS |
| `p1D` | Disable program 1 to 4 |
| `pc` | Read the programs |

In every text, `??` shows a smiley and the heart emoji ❤️ (`E2 9D A4 EF B8 8F`) shows a heart.
Firmware 1.9 adds more emojis, each sent as a single byte:

| Byte | Emoji |
|---|---|
| `E4` | 🎄 Christmas tree |
| `E5` | ⭐ Star |
| `E6` | ☀️ Sun |
| `E7` | ❄️ Snowflake |
| `E8` | 🎵 Music note |
| `E9` | ☕ Coffee cup |

## License

[MIT](LICENSE)
