package app.leddisplay.protocol

import kotlinx.coroutines.delay

/** Sends one command at a time: every chunk waits for the previous write to complete. */
class Sender(
    private val chunkSize: Int,
    private val chunkDelayMs: Long,
    private val write: suspend (ByteArray) -> Unit,
) {
    suspend fun send(command: Outgoing) {
        val chunks = Framing.chunks(Framing.encode(command.body, command.symbols), chunkSize)
        chunks.forEachIndexed { index, chunk ->
            if (index > 0) delay(chunkDelayMs)
            write(chunk)
        }
        delay(command.gapMs)
    }

    companion object {
        /** Payload of a BLE packet with the default MTU, which HM-10 style modules use. */
        const val BLE_CHUNK_BYTES = 20

        /** Pause between BLE chunks. Raise this if the display loses characters. */
        const val BLE_CHUNK_DELAY_MS = 20L
    }
}

/** A command plus the pause the firmware needs after it. */
data class Outgoing(val body: String, val gapMs: Long, val symbols: Boolean = false) {
    companion object {
        /**
         * The firmware copies text from its receive buffer to EEPROM byte by byte, while new data
         * already overwrites that buffer. Worst case (199 characters, program): 2 settings + 199
         * characters + 0D = 202 writes. One write takes 26,368 cycles of the internal 8 MHz
         * oscillator = 3.3 ms, 3.7 ms if that runs 10 % slow. 202 x 3.7 ms = 0.75 s.
         */
        const val TEXT_GAP_MS = 1000L
        const val SHORT_GAP_MS = 100L

        fun text(body: String, symbols: Boolean = false) = Outgoing(body, TEXT_GAP_MS, symbols)
        fun short(body: String) = Outgoing(body, SHORT_GAP_MS)
    }
}
