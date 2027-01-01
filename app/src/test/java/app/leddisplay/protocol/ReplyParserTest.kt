package app.leddisplay.protocol

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ReplyParserTest {
    private val parser = ReplyParser()

    private fun feed(text: String) = parser.feed(text.toByteArray(Charsets.ISO_8859_1))

    @Test
    fun brightnessIsNotShownAsText() {
        assertEquals(listOf(Reply.Brightness(7)), feed("i=07"))
    }

    @Test
    fun brightnessSplitAnywhere() {
        for (cut in 1..3) {
            val parser = ReplyParser()
            val all = parser.feed("i=12".take(cut).toByteArray()) + parser.feed("i=12".drop(cut).toByteArray())
            assertEquals("cut at $cut", listOf(Reply.Brightness(12)), all)
        }
    }

    @Test
    fun brightnessBetweenTexts() {
        assertEquals(
            listOf(Reply.Text("-OK !\r\n"), Reply.Brightness(3), Reply.Text("-OK !\r\n")),
            feed("-OK !\r\ni=03-OK !\r\n"),
        )
    }

    @Test
    fun storedProgramTextDoesNotMoveTheSlider() {
        val line = "P1 E 05 20 : |wifi=12 i=03|\r\n"
        assertEquals(listOf(Reply.Text(line)), feed(line))
    }

    @Test
    fun valuesOutOfRangeAreText() {
        assertEquals(listOf(Reply.Text("i=99")), feed("i=99"))
    }

    @Test
    fun unfinishedReplyIsShownAfterFlush() {
        assertTrue(feed("i").isEmpty())
        assertTrue(parser.hasPending)
        assertEquals(listOf(Reply.Text("i")), parser.flush())
    }
}
