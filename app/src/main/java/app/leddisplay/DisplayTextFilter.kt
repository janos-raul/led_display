package app.leddisplay

import android.text.InputFilter
import android.text.Spanned
import app.leddisplay.protocol.DisplayText
import app.leddisplay.protocol.TextTarget

/** Keeps out everything the chosen mode cannot show. Deleting always works. */
class DisplayTextFilter(
    private val target: () -> TextTarget?,
    private val onProblem: (DisplayText.Problem) -> Unit,
) : InputFilter {
    override fun filter(
        source: CharSequence, start: Int, end: Int, dest: Spanned, dstart: Int, dend: Int,
    ): CharSequence? {
        val typed = source.substring(start, end)
        val accepted = DisplayText.accept(
            dest.substring(0, dstart), typed, dest.substring(dend), target(),
        )
        accepted.problem?.let(onProblem)
        return if (accepted.text == typed) null else accepted.text
    }
}
