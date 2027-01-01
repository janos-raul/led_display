package app.leddisplay.protocol

/**
 * Text as typed by the user, where every [Symbol] appears as a real emoji.
 *
 * The firmware translates them in every text (Line 1 and Line 2 since version 1.9). Its length
 * limits count the symbols shown, not the bytes sent.
 */
object DisplayText {
    enum class Problem { UNSUPPORTED, TOO_LONG }

    class Accepted(val text: String, val problem: Problem?)

    fun hasSymbols(text: String) = Symbol.entries.any { it.text in text }

    /** How many places on the display [text] takes. */
    fun length(text: String): Int {
        val shown = text.replace(Symbol.SMILEY.text, "??").replace("??", "?")
        return shown.codePointCount(0, shown.length)
    }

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
            val symbol = Symbol.similarTo(code)
            val piece = symbol?.text ?: String(Character.toChars(code))
            if (symbol == null && !Framing.isSupported(piece[0])) {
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
