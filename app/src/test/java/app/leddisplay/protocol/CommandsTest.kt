package app.leddisplay.protocol

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.Locale

class CommandsTest {
    private val left1 = TextTarget.Scroll(DisplayLine.LINE_1, Direction.LEFT)

    @Test
    fun simpleCommands() {
        assertEquals(
            listOf("y", "?", "x", "t", "r", "pc", "s", "w", "v"),
            listOf(
                Commands.SYNC, Commands.INFO, Commands.CLEAR, Commands.TEST, Commands.RESET,
                Commands.READ_PROGRAMS, Commands.SUMMER_TIME, Commands.WINTER_TIME,
                Commands.VISUALIZATION,
            ),
        )
    }

    @Test
    fun brightnessHasTwoDigits() {
        assertEquals("i=00", Commands.brightness(0))
        assertEquals("i=07", Commands.brightness(7))
        assertEquals("i=14", Commands.brightness(14))
        assertThrows(IllegalArgumentException::class.java) { Commands.brightness(15) }
    }

    @Test
    fun setTime() {
        assertEquals("q090503,010227", Commands.setTime(9, 5, 3, 1, 2, 2027))
        assertEquals("q235959,311299", Commands.setTime(23, 59, 59, 31, 12, 2099))
    }

    @Test
    fun digitsDoNotDependOnPhoneLanguage() {
        val old = Locale.getDefault()
        try {
            Locale.setDefault(Locale.forLanguageTag("ar-EG-u-nu-arab"))
            assertEquals("i=07", Commands.brightness(7))
            assertEquals("q090503,010227", Commands.setTime(9, 5, 3, 1, 2, 2027))
        } finally {
            Locale.setDefault(old)
        }
    }

    @Test
    fun lineFunctions() {
        assertEquals(
            listOf("ln1,o", "ln1,d", "ln1,c", "ln1,e", "ln1,i"),
            LineFunction.entries.map { Commands.lineFunction(1, it) },
        )
        assertEquals("ln2,o", Commands.lineFunction(2, LineFunction.CLOCK))
    }

    @Test
    fun scrollingText() {
        assertEquals("ln1,l,20,Hello", Commands.text(left1, "Hello", 20, 5))
        assertEquals(
            "ln2,r,05,Hello",
            Commands.text(TextTarget.Scroll(DisplayLine.LINE_2, Direction.RIGHT), "Hello", 5, 5),
        )
        assertEquals(
            "lnu,l,99,a,b",
            Commands.text(TextTarget.Scroll(DisplayLine.BOTH, Direction.LEFT), "a,b", 99, 5),
        )
    }

    @Test
    fun staticText() {
        assertEquals("ln1,t,Hi", Commands.text(TextTarget.Static(DisplayLine.LINE_1), "Hi", 20, 5))
        assertEquals("lnu,t,Hi", Commands.text(TextTarget.Static(DisplayLine.BOTH), "Hi", 20, 5))
    }

    @Test
    fun programs() {
        assertEquals("p1E,05,20,Hello", Commands.text(TextTarget.Program(1), "Hello", 20, 5))
        assertEquals("p4E,14,01,Hello", Commands.text(TextTarget.Program(4), "Hello", 1, 14))
        assertEquals("p3D", Commands.disableProgram(3))
    }

    @Test
    fun speedAndDurationLimits() {
        for (speed in listOf(0, 100)) {
            assertThrows(IllegalArgumentException::class.java) { Commands.text(left1, "x", speed, 5) }
        }
        for (duration in listOf(0, 15)) {
            assertThrows(IllegalArgumentException::class.java) {
                Commands.text(TextTarget.Program(1), "x", 20, duration)
            }
        }
    }

    @Test
    fun lengthLimitsPerMode() {
        assertEquals(10..199, left1.lengthRange)
        assertEquals(1..8, TextTarget.Static(DisplayLine.LINE_2).lengthRange)
        assertEquals(1..4, TextTarget.Static(DisplayLine.BOTH).lengthRange)
        assertEquals(5..198, TextTarget.Scroll(DisplayLine.BOTH, Direction.LEFT).lengthRange)
        assertEquals(5..199, TextTarget.Scroll(DisplayLine.BOTH, Direction.RIGHT).lengthRange)
        assertEquals(1..199, TextTarget.Program(1).lengthRange)
    }

    @Test
    fun longestTextFitsTheBufferInEveryMode() {
        val targets = DisplayLine.entries.flatMap { line ->
            Direction.entries.map { TextTarget.Scroll(line, it) } + TextTarget.Static(line)
        } + (1..4).map { TextTarget.Program(it) }
        for (target in targets) {
            val bytes = Framing.encode(Commands.text(target, "W".repeat(target.lengthRange.last), 99, 14))
            assertTrue("$target: ${bytes.size}", bytes.size <= Framing.MAX_COMMAND_BYTES)
        }
    }
}
