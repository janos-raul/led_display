package app.leddisplay.protocol

/**
 * The emojis in the fonts of the display. [fontCode] is how the firmware stores them and how Read
 * Program returns them, [bytes] is how they are sent. [similar] ones from the keyboard become [text].
 * The ones after the smiley exist since firmware 1.9, older versions show * instead.
 */
enum class Symbol(val text: String, val fontCode: Int, val bytes: ByteArray, val similar: Set<Int>) {
    /** The firmware skips the 5 bytes after E2. This is the UTF-8 form of the emoji. */
    HEART(
        "\u2764", 0xE2, bytes(0xE2, 0x9D, 0xA4, 0xEF, 0xB8, 0x8F),
        setOf(0x2764, 0x2665, 0x1F5A4, 0x1F90D, 0x1F90E, 0x1F9E1) + (0x1F493..0x1F49C),
    ),
    /** Sent as "??". */
    SMILEY("\uD83D\uDE42", 0xE3, bytes(0x3F, 0x3F), setOf(0x263A, 0x1F642) + (0x1F600..0x1F60A)),
    TREE("\uD83C\uDF84", 0xE4, bytes(0xE4), setOf(0x1F384, 0x1F332)),
    STAR("\u2B50", 0xE5, bytes(0xE5), setOf(0x2B50, 0x2605, 0x1F31F)),
    SUN("\u2600", 0xE6, bytes(0xE6), setOf(0x2600, 0x1F31E)),
    SNOWFLAKE("\u2744", 0xE7, bytes(0xE7), setOf(0x2744)),
    NOTE("\uD83C\uDFB5", 0xE8, bytes(0xE8), setOf(0x1F3B5, 0x1F3B6, 0x266A, 0x266B)),
    COFFEE("\u2615", 0xE9, bytes(0xE9), setOf(0x2615));

    companion object {
        fun similarTo(codePoint: Int): Symbol? = entries.find { codePoint in it.similar }

        fun withFontCode(code: Int): Symbol? = entries.find { it.fontCode == code }

        /** The symbol that starts at [index] of [text]. */
        fun at(text: String, index: Int): Symbol? = entries.find { text.startsWith(it.text, index) }
    }
}

private fun bytes(vararg values: Int) = ByteArray(values.size) { values[it].toByte() }
