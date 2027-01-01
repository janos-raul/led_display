package app.leddisplay.protocol

/** Turns commands into bytes. One byte per character, always ending with 0D 0A. */
object Framing {
    /**
     * The firmware buffer is 226 bytes, but byte 226 triggers its overflow handling, and whatever
     * follows is then executed as a new command. So 225 is the most that may ever be sent.
     */
    const val MAX_COMMAND_BYTES = 225
    const val MAX_BODY_BYTES = MAX_COMMAND_BYTES - 2

    fun isSupported(c: Char): Boolean = c in ' '..'~'

    fun encode(command: String): ByteArray {
        require(command.isNotEmpty()) { "empty command" }
        require(command.all(::isSupported)) { "unsupported character" }
        require(command.length <= MAX_BODY_BYTES) { "command too long: ${command.length}" }
        return command.toByteArray(Charsets.US_ASCII) + byteArrayOf(0x0D, 0x0A)
    }

    fun chunks(bytes: ByteArray, size: Int): List<ByteArray> {
        require(size > 0)
        return (bytes.indices step size).map { bytes.copyOfRange(it, minOf(it + size, bytes.size)) }
    }
}
