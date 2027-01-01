package app.leddisplay.protocol

import java.io.ByteArrayOutputStream

/** Turns commands into bytes. One byte per character, always ending with 0D 0A. */
object Framing {
    /**
     * The firmware buffer is 226 bytes, but byte 226 triggers its overflow handling, and whatever
     * follows is then executed as a new command. So 225 is the most that may ever be sent.
     */
    const val MAX_COMMAND_BYTES = 225
    const val MAX_BODY_BYTES = MAX_COMMAND_BYTES - 2

    fun isSupported(c: Char): Boolean = c in ' '..'~'

    /** Heart and smiley are only translated if [symbols] is set, otherwise they are refused. */
    fun encode(command: String, symbols: Boolean = false): ByteArray {
        require(command.isNotEmpty()) { "empty command" }
        require(symbols || !DisplayText.hasSymbols(command)) { "symbols not allowed here" }
        val bytes = body(command)
        require(bytes.size <= MAX_BODY_BYTES) { "command too long: ${bytes.size}" }
        return bytes + byteArrayOf(0x0D, 0x0A)
    }

    /** Bytes [command] needs in the receive buffer, including 0D 0A. */
    fun size(command: String): Int = body(command).size + 2

    private fun body(command: String): ByteArray {
        val out = ByteArrayOutputStream()
        var i = 0
        while (i < command.length) {
            when {
                command.startsWith(DisplayText.HEART, i) -> {
                    out.write(HEART_BYTES, 0, HEART_BYTES.size)
                    i += DisplayText.HEART.length
                }
                command.startsWith(DisplayText.SMILEY, i) -> {
                    out.write(SMILEY_BYTES, 0, SMILEY_BYTES.size)
                    i += DisplayText.SMILEY.length
                }
                else -> {
                    require(isSupported(command[i])) { "unsupported character" }
                    out.write(command[i].code)
                    i++
                }
            }
        }
        return out.toByteArray()
    }

    fun chunks(bytes: ByteArray, size: Int): List<ByteArray> {
        require(size > 0)
        return (bytes.indices step size).map { bytes.copyOfRange(it, minOf(it + size, bytes.size)) }
    }

    /** E2 is the heart, the firmware skips the other 5. This is the UTF-8 form of the emoji. */
    private val HEART_BYTES = byteArrayOf(
        0xE2.toByte(), 0x9D.toByte(), 0xA4.toByte(), 0xEF.toByte(), 0xB8.toByte(), 0x8F.toByte(),
    )
    private val SMILEY_BYTES = "??".toByteArray(Charsets.US_ASCII)
}
