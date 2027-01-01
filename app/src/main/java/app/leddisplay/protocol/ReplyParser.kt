package app.leddisplay.protocol

sealed interface Reply {
    data class Text(val text: String) : Reply
    data class Brightness(val level: Int) : Reply
}

/**
 * Separates "i=NN" from normal text. The firmware sends i=NN without a line ending and Bluetooth
 * may cut it anywhere, so an unfinished "i=N" at the end is kept until more data arrives or
 * [flush] is called. It only counts at the start of a line, so that a stored program text which
 * happens to contain "i=" cannot move the slider.
 */
class ReplyParser {
    private val pending = StringBuilder()
    private var lineStart = true

    val hasPending: Boolean get() = pending.isNotEmpty()

    fun feed(bytes: ByteArray): List<Reply> {
        pending.append(String(bytes, Charsets.ISO_8859_1))
        return parse(final = false)
    }

    fun flush(): List<Reply> = parse(final = true)

    private fun parse(final: Boolean): List<Reply> {
        val out = mutableListOf<Reply>()
        val text = StringBuilder()
        var i = 0
        while (i < pending.length) {
            if (lineStart && pending[i] == 'i') {
                val rest = pending.substring(i, minOf(i + 4, pending.length))
                val level = BRIGHTNESS.matchEntire(rest)?.groupValues?.get(1)?.toInt()
                if (level != null && level in Commands.BRIGHTNESS_RANGE) {
                    if (text.isNotEmpty()) out += Reply.Text(text.toString())
                    text.clear()
                    out += Reply.Brightness(level)
                    i += 4
                    continue
                }
                if (!final && PARTIAL.matches(rest)) break
            }
            val c = pending[i++]
            lineStart = c == '\n'
            // Read Program returns stored symbols as their single font codes.
            when (c) {
                '\u00E2' -> text.append(DisplayText.HEART)
                '\u00E3' -> text.append(DisplayText.SMILEY)
                else -> text.append(c)
            }
        }
        pending.delete(0, i)
        if (text.isNotEmpty()) out += Reply.Text(text.toString())
        return out
    }

    private companion object {
        val BRIGHTNESS = Regex("i=(\\d\\d)")
        val PARTIAL = Regex("i(=\\d?)?")
    }
}
