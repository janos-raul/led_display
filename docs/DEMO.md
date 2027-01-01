# Demonstration

Pictures of the real display (16 modules of 8x8 LEDs) running firmware 1.9, taken from a video.

## Start screen

After power-on, rings spread from the center. Then a bar sweeps over the display and leaves the name and version behind it.

![Rings spreading from the center](images/start-rings.jpg)
![Start screen with the text LED 1.9 Display](images/start-text.jpg)

## Two independent lines

Each line has its own mode. Here line 1 shows a static text with a heart, while a longer text scrolls on line 2.

![Static text on line 1, scrolling text on line 2](images/scrolling.jpg)

Heart, star, snowflake and sun in the small font:

![Emojis on line 2](images/emojis.jpg)

## Display test

Started with **Display Test** in the app or the command `t`. It takes about 50 seconds, and any other command ends it.

**1. Module names.** A module in the wrong place or turned around is easy to spot.

![Modules named 1 to 8 and A to H](images/test-1-names.jpg)

**2. One module after the other.**

![A single module fully lit](images/test-2-modules.jpg)

**3. Rows and columns.** A line moves from top to bottom, then from left to right.

![One row lit](images/test-3-rows.jpg)
![Column moving to the right](images/test-3-columns.jpg)

**4. Checkerboard.** Every other LED is lit, then the opposite ones.

![Checkerboard pattern](images/test-4-checkerboard.jpg)

**5. Brightness.** All levels from 0 to 14, with a growing bar.

![Brightness level with a bar](images/test-5-brightness.jpg)

**6. All LEDs for 30 seconds.** Shows single dead LEDs and whether the power supply is strong enough.

![All LEDs lit](images/test-6-all.jpg)

[Back to the README](https://github.com/janos-raul/led_display#readme)
