# Hardware files

Everything needed to make the boards of the 64x16 display. You need **one controller board** and **four LED boards**. How to connect them is in the [main README](../README.md#connecting-the-boards).

| | Controller board | LED board |
|---|---|---|
| Schematic | [PDF](controller/schematic.pdf) | [PDF](led-board/schematic.pdf) |
| Gerber files, rev 02 (not built yet) | [gerbers.zip](controller/gerbers.zip) | [gerbers.zip](led-board/gerbers.zip) |
| Gerber files, VER 01 (built, works) | [gerbers-ver01.zip](controller/gerbers-ver01.zip) | [gerbers-ver01.zip](led-board/gerbers-ver01.zip) |
| KiCad project | [controller/](controller) | [led-board/](led-board) |
| Size, 2 layers, 1.6 mm | 142 x 106 mm | 239 x 59 mm |

The KiCad files were saved with KiCad 9 and need that version or newer.

> **Warning:** the controller board carries mains voltage at J5 and at the power module U1.

## Board versions

| | rev 02 | VER 01 |
|---|---|---|
| Gerber files | `gerbers.zip` | `gerbers-ver01.zip` |
| KiCad files and PDF schematics | yes | no |
| Built | **not yet**, only checked in KiCad | yes, works |

Both versions have the same connections. What changed in rev 02:

- **Controller:** the screw terminals were drawn the wrong way round and are now turned, with larger pads. Some tracks moved.
- **LED board:** capacitors C3 and C9 moved slightly.

On the controller, the pins of the GPS, DS18B20 and LINE terminals are numbered from the other end in rev 02. The signals are in the same places on both boards, so **follow the names printed on the board, not the pin numbers**. The controller has its version printed next to the KiCad logo.

Some 3D models, such as those of the screw terminals and the L7805, are not included, so these parts are missing in the 3D view of KiCad.

## Parts: controller board

| Qty | Part | Package | Reference |
|---|---|---|---|
| 1 | ATmega1284P-A | TQFP-44 | U2 |
| 3 | ULN2803A | DIP-18, socket | U4, U5, U6 |
| 1 | L7805 | D2PAK | U3 |
| 1 | AC/DC power module, 12 V / 1 A | | U1 |
| 1 | Crystal 20 MHz | SMD | Y1 |
| 1 | LED 5 mm | through hole | D1 |
| 29 | Resistor 220 Ω | 1206 | R1, R4 to R31 |
| 1 | Resistor 1k | 1206 | R2 |
| 1 | Resistor 10k | 1206 | R3 |
| 10 | Capacitor 100 nF | 1206 | C3, C4, C6, C7, C8, C10, C11, C12, C14, C15 |
| 1 | Capacitor 10 nF | 1206 | C5 |
| 2 | Capacitor 22 pF | 1206 | C1, C2 |
| 1 | Capacitor 2200 µF / 16 V | 12.5 mm, 5 mm pitch | C9 |
| 1 | Capacitor 1000 µF / 6.3 V | 12.5 mm, 5 mm pitch | C13 |
| 3 | Capacitor 1000 µF / 6.3 V | SMD 8 x 10.2 mm | C16, C17, C18 |
| 1 | Screw terminal, 2 pins, 5 mm | | J5 mains |
| 2 | Screw terminal, 3 pins, 5 mm | | J1 GPS, J3 DS18B20 |
| 22 | Screw terminal, 4 pins, 5 mm | | J6 to J27, LINE-1 to LINE-22 |
| 1 | Pin header, 5 pins, 2.54 mm | | J2 ISP |
| 1 | Pin header, 6 pins, 2.54 mm | | J4 Bluetooth |

The 64x16 firmware uses only LINE-2 and LINE-4. Both are driven by U4, so U5, U6 and the other LINE terminals are not needed for this display.

## Parts: one LED board

| Qty | Part | Package | Reference |
|---|---|---|---|
| 4 | 2088AS 8x8 LED matrix | 60 x 60 mm | U3, U5, U7, U10 |
| 4 | MAX7219 | SOP-24 wide | U1, U4, U6, U8 |
| 2 | L7805 | D2PAK | U2, U9 |
| 4 | Resistor 10k (marked 103) | 1206 | R1 to R4 |
| 6 | Capacitor 100 nF | 1206 | C1, C4, C5, C6, C7, C10 |
| 2 | Capacitor 1000 µF / 6.3 V | 12.5 mm, 5 mm pitch | C3, C9 |
| 2 | Capacitor 2200 µF / 16 V | 12.5 mm, 5 mm pitch | C2, C8 |
| 2 | Screw terminal, 6 pins, 5 mm | | J1 input, J2 output |

The Bluetooth module, the GPS module, the DS18B20 sensor and the 12 V supply for the LED boards are separate parts.

## License

[MIT](../LICENSE), like the rest of the project.
