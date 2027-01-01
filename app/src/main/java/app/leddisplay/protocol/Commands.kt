package app.leddisplay.protocol

/** Builds the exact command strings the display firmware understands (without the 0D 0A ending). */
object Commands {
    const val SYNC = "y"
    const val INFO = "?"
    const val CLEAR = "x"
    const val TEST = "t"
    const val RESET = "r"
    const val READ_PROGRAMS = "pc"
    const val SUMMER_TIME = "s"
    const val WINTER_TIME = "w"

    val SPEED_RANGE = 1..99
    val DURATION_RANGE = 1..14
    val BRIGHTNESS_RANGE = 0..14

    fun brightness(level: Int): String {
        require(level in BRIGHTNESS_RANGE) { "brightness $level" }
        return "i=" + twoDigits(level)
    }

    /** Date and time as plain digits: HHmmss,ddMMyy. */
    fun setTime(hour: Int, minute: Int, second: Int, day: Int, month: Int, year: Int): String =
        "q" + twoDigits(hour) + twoDigits(minute) + twoDigits(second) + "," +
            twoDigits(day) + twoDigits(month) + twoDigits(year % 100)

    fun lineFunction(line: Int, function: LineFunction): String {
        require(line in 1..2) { "line $line" }
        return "ln$line,${function.code}"
    }

    fun disableProgram(program: Int): String {
        require(program in 1..4) { "program $program" }
        return "p${program}D"
    }

    /** [speed] is ignored for static text and [duration] for everything except programs. */
    fun text(target: TextTarget, text: String, speed: Int, duration: Int): String = when (target) {
        is TextTarget.Static -> "${target.line.code},t,$text"
        is TextTarget.Scroll -> {
            require(speed in SPEED_RANGE) { "speed $speed" }
            "${target.line.code},${target.direction.code},${twoDigits(speed)},$text"
        }
        is TextTarget.Program -> {
            require(speed in SPEED_RANGE) { "speed $speed" }
            require(duration in DURATION_RANGE) { "duration $duration" }
            "p${target.number}E,${twoDigits(duration)},${twoDigits(speed)},$text"
        }
    }

    // Not String.format: that would use the phone's own digits in some languages.
    private fun twoDigits(value: Int): String = value.toString().padStart(2, '0')
}

enum class LineFunction(val code: Char) {
    CLOCK('o'), DATE('d'), TEMPERATURE('c'), EFFECT('e'), INVERT('i')
}

enum class DisplayLine(val code: String) { LINE_1("ln1"), LINE_2("ln2"), BOTH("lnu") }

enum class Direction(val code: Char) { LEFT('l'), RIGHT('r') }

/** Where the text goes. The firmware has different length limits for each. */
sealed interface TextTarget {
    /** Limits found in the firmware, in symbols shown, without the 0D. */
    val lengthRange: IntRange

    /** Heart and smiley exist only in the 16x16 font and the code that feeds it. */
    val supportsSymbols: Boolean

    data class Scroll(val line: DisplayLine, val direction: Direction) : TextTarget {
        override val lengthRange
            get() = when {
                line != DisplayLine.BOTH -> 10..199
                direction == Direction.LEFT -> 5..198
                else -> 5..199
            }
        override val supportsSymbols get() = line == DisplayLine.BOTH
    }

    data class Static(val line: DisplayLine) : TextTarget {
        override val lengthRange get() = if (line == DisplayLine.BOTH) 1..4 else 1..8
        override val supportsSymbols get() = line == DisplayLine.BOTH
    }

    data class Program(val number: Int) : TextTarget {
        init {
            require(number in 1..4) { "program $number" }
        }

        override val lengthRange get() = 1..199
        override val supportsSymbols get() = true
    }

    companion object {
        /** Longest text any mode accepts. */
        const val MAX_LENGTH = 199
    }
}
