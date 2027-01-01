package app.leddisplay

import android.text.InputFilter
import android.text.Spanned
import app.leddisplay.protocol.Framing

/** Drops characters the display font does not have and everything beyond [maxLength]. */
class SupportedCharsFilter(
    private val maxLength: () -> Int,
    private val onUnsupported: () -> Unit,
    private val onTooLong: () -> Unit,
) : InputFilter {
    override fun filter(
        source: CharSequence, start: Int, end: Int, dest: Spanned, dstart: Int, dend: Int,
    ): CharSequence? {
        val typed = source.subSequence(start, end)
        val clean = typed.filter(Framing::isSupported)
        if (clean.length < typed.length) onUnsupported()

        // Deleting or replacing must still work when the text is already too long.
        val room = maxOf(maxLength() - (dest.length - (dend - dstart)), 0)
        if (clean.length > room) onTooLong()
        val accepted = clean.take(room)
        return if (accepted.length == typed.length) null else accepted
    }
}
