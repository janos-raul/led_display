package app.leddisplay.protocol

import app.leddisplay.protocol.DisplayText.Problem
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

private val HEART = Symbol.HEART.text
private val SMILEY = Symbol.SMILEY.text

class DisplayTextTest {
    private val allSymbols = Symbol.entries.joinToString("") { it.text }
    private val program = TextTarget.Program(1)
    private val static2x16 = TextTarget.Static(DisplayLine.BOTH)
    private val scroll2x16 = TextTarget.Scroll(DisplayLine.BOTH, Direction.LEFT)
    private val line1 = TextTarget.Scroll(DisplayLine.LINE_1, Direction.LEFT)
    private val heartBytes = listOf(0xE2, 0x9D, 0xA4, 0xEF, 0xB8, 0x8F).map { it.toByte() }

    private fun encode(target: TextTarget, text: String) =
        Framing.encode(Commands.text(target, text, 20, 5), symbols = true)

    /** What the firmware keeps: get_chr and the same loop for 2x16 and programs, up to 0D. */
    private fun firmware(bytes: ByteArray, start: Int): List<Int> {
        val out = mutableListOf<Int>()
        var y = start
        while (true) {
            var c = bytes[y++].toInt() and 0xFF
            if (c == 0xE2) y += 5
            if (c == 0x3F && bytes[y].toInt() == 0x3F) {
                c = 0xE3
                y++
            }
            if (c == 0x0D) return out
            out += c
        }
    }

    @Test
    fun firmwareReadsBackTheSymbols() {
        val text = "a${HEART}b${SMILEY}c$HEART$HEART$SMILEY"
        val expected = listOf(0x61, 0xE2, 0x62, 0xE3, 0x63, 0xE2, 0xE2, 0xE3)
        assertEquals(expected, firmware(encode(program, text), 10))
        assertEquals(expected, firmware(encode(scroll2x16, text), 9))
        assertEquals(expected, firmware(encode(line1, text), 9))
        assertEquals(expected, firmware(encode(TextTarget.Static(DisplayLine.LINE_2), text), 6))
    }

    @Test
    fun firmwareReadsBackEverySymbol() {
        val codes = (0xE2..0xE9).toList()
        assertEquals(codes, Symbol.entries.map { it.fontCode })
        assertEquals(codes, firmware(encode(program, allSymbols), 10))
        assertEquals(codes, firmware(encode(TextTarget.Static(DisplayLine.LINE_1), allSymbols), 6))
        assertEquals(8, DisplayText.length(allSymbols))
        val reply = ByteArray(codes.size) { codes[it].toByte() }
        assertEquals(listOf(Reply.Text(allSymbols)), ReplyParser().feed(reply))
    }

    @Test
    fun newSymbolsNeedOnlyOneByte() {
        for (symbol in Symbol.entries.drop(2)) {
            val text = DisplayText.accept("", symbol.text.repeat(300), "", program).text
            assertEquals(199, DisplayText.length(text))
            assertEquals(10 + 199 + 2, encode(program, text).size)
        }
    }

    @Test
    fun symbolsAreRefusedInOtherCommands() {
        for (symbol in Symbol.entries) {
            assertThrows(IllegalArgumentException::class.java) { Framing.encode("x${symbol.text}") }
        }
        assertThrows(IllegalArgumentException::class.java) { Framing.encode("x$HEART") }
    }

    @Test
    fun textFullOfHeartsNeverExceedsTheBuffer() {
        for (target in listOf(program, line1, scroll2x16, TextTarget.Scroll(DisplayLine.BOTH, Direction.RIGHT))) {
            val accepted = DisplayText.accept("", HEART.repeat(300), "", target)
            assertEquals(Problem.TOO_LONG, accepted.problem)
            assertEquals(35, accepted.text.length)
            val bytes = encode(target, accepted.text)
            assertTrue("${bytes.size}", bytes.size <= 225)
            assertFalse(DisplayText.fits(accepted.text + HEART, target))
            assertEquals(List(35) { 0xE2 }, firmware(bytes, if (target == program) 10 else 9))
        }
    }

    @Test
    fun remainingSpaceAfterHeartsCanBeFilledExactly() {
        val text = DisplayText.accept("", HEART.repeat(35) + "x".repeat(50), "", program).text
        assertEquals(225, encode(program, text).size)
    }

    @Test
    fun staticTextCountsSymbolsNotBytes() {
        val line2 = TextTarget.Static(DisplayLine.LINE_2)
        assertEquals(HEART.repeat(8), DisplayText.accept("", HEART.repeat(9), "", line2).text)
        assertEquals(HEART.repeat(4), DisplayText.accept("", HEART.repeat(5), "", static2x16).text)
        assertEquals(SMILEY.repeat(4), DisplayText.accept("", SMILEY.repeat(5), "", static2x16).text)
        assertTrue(DisplayText.fits("????????", static2x16))
    }

    @Test
    fun heartSplitAcrossTwoChunks() {
        // 9 bytes of header, so these paddings put each possible cut through the heart at 20.
        for (inFirstChunk in 1..5) {
            val padding = "x".repeat(20 - 9 - inFirstChunk)
            val bytes = encode(scroll2x16, "$padding${HEART}end")
            val chunks = Framing.chunks(bytes, 20)
            assertEquals(heartBytes.take(inFirstChunk), chunks[0].takeLast(inFirstChunk))
            assertEquals(heartBytes.drop(inFirstChunk), chunks[1].take(6 - inFirstChunk))
            assertArrayEquals(bytes, chunks.reduce(ByteArray::plus))
            assertEquals(
                padding.map { it.code } + 0xE2 + "end".map { it.code },
                firmware(chunks.reduce(ByteArray::plus), 9),
            )
        }
    }

    @Test
    fun lengthMatchesTheFirmware() {
        for (text in listOf("abcde", "a??cd", "a?b", "abcd?", "???", "????", "ab$SMILEY?", HEART, "?")) {
            assertEquals(text, firmware(encode(program, text), 10).size, DisplayText.length(text))
        }
    }

    @Test
    fun typingRules() {
        assertEquals("$HEART$SMILEY", DisplayText.accept("", HEART + SMILEY, "", null).text)
        val emoji = DisplayText.accept("", "$HEART\uFE0F", "", program)
        assertEquals(HEART, emoji.text)
        assertEquals(null, emoji.problem)
        val mixed = DisplayText.accept("", "é\uD83D\uDE80a\nb", "", program)
        assertEquals("ab", mixed.text)
        assertEquals(Problem.UNSUPPORTED, mixed.problem)
    }

    @Test
    fun similarKeyboardEmojisBecomeTheOnesOfTheDisplay() {
        for (heart in listOf("\u2665", "\u2764\uFE0F", "\uD83D\uDC96", "\uD83D\uDC99", "\uD83E\uDDE1")) {
            assertEquals(HEART, DisplayText.accept("", heart, "", scroll2x16).text)
        }
        for (face in listOf("\uD83D\uDE00", "\uD83D\uDE0A", "\u263A\uFE0F", "\uD83D\uDE42")) {
            val accepted = DisplayText.accept("", face, "", scroll2x16)
            assertEquals(SMILEY, accepted.text)
            assertEquals(null, accepted.problem)
            assertEquals(SMILEY, DisplayText.accept("", face, "", line1).text)
        }
    }

    @Test
    fun everySymbolCanBeTyped() {
        val accepted = DisplayText.accept("", Symbol.entries.joinToString("") { it.text + "\uFE0F" }, "", line1)
        assertEquals(allSymbols, accepted.text)
        assertEquals(null, accepted.problem)
        for (symbol in Symbol.entries) for (code in symbol.similar) {
            assertEquals(symbol, Symbol.similarTo(code))
        }
    }

    @Test
    fun readProgramShowsStoredSymbols() {
        val reply = "P1 E 05 20 : |a".toByteArray() + 0xE2.toByte() + 0xE3.toByte()
        assertEquals(listOf(Reply.Text("P1 E 05 20 : |a$HEART$SMILEY")), ReplyParser().feed(reply))
    }
}
