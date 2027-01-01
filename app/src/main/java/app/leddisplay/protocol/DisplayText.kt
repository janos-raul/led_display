package app.leddisplay.protocol

/**
 * Text as typed by the user, where a heart and a smiley may appear as real symbols.
 *
 * The firmware translates them in every text (Line 1 and Line 2 since version 1.9): E2 means heart
 * and skips the next 5 bytes, "??" means smiley. Its length limits count the symbols shown, not
 * the bytes sent.
 */
object DisplayText {
    const val HEART = "\u2764"
    const val SMILEY = "\uD83D\uDE42"

    /** The display has one heart and one smiley, so similar ones from the keyboard become those. */
    private val HEARTS = setOf(0x2764, 0x2665, 0x1F5A4, 0x1F90D, 0x1F90E, 0x1F9E1) + (0x1F493..0x1F49C)
    private val SMILEYS = setOf(0x263A, 0x1F642) + (0x1F600..0x1F60A)

    enum class Problem { UNSUPPORTED, TOO_LONG }

    class Accepted(val text: String, val problem: Problem?)

    fun hasSymbols(text: String) = HEART in text || SMILEY in text

    /** How many places on the display [text] takes. */
    fun length(text: String): Int = text.replace(SMILEY, "??").replace("??", "?").length

    /** Both limits: what the mode can show and what fits into the receive buffer. */
    fun fits(text: String, target: TextTarget?): Boolean {
        if (target == null) return length(text) <= TextTarget.MAX_LENGTH
        val bytes = Framing.size(Commands.text(target, text, speed = 1, duration = 1))
        return length(text) <= target.lengthRange.last &&
            bytes <= Framing.MAX_COMMAND_BYTES
    }

    /** The part of [typed] that may be inserted between [before] and [after]. */
    fun accept(before: String, typed: String, after: String, target: TextTarget?): Accepted {
        var problem: Problem? = null
        val out = StringBuilder()
        var i = 0
        while (i < typed.length) {
            val code = typed.codePointAt(i)
            i += Character.charCount(code)
            // Invisible "show as emoji" mark that keyboards add, for example after a heart.
            if (code == 0xFE0F) continue
            val piece = when (code) {
                in HEARTS -> HEART
                in SMILEYS -> SMILEY
                else -> String(Character.toChars(code))
            }
            if (piece != HEART && piece != SMILEY && !Framing.isSupported(piece[0])) {
                problem = Problem.UNSUPPORTED
                continue
            }
            if (!fits(before + out + piece + after, target)) {
                problem = Problem.TOO_LONG
                break
            }
            out.append(piece)
        }
        return Accepted(out.toString(), problem)
    }
}
