package app.leddisplay

import android.os.Bundle
import android.util.Log
import app.leddisplay.bluetooth.Link
import app.leddisplay.bluetooth.LinkListener
import app.leddisplay.protocol.Sender

/** Debug builds only: the normal screen, connected to an imitation of the display. */
class DemoActivity : MainActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) model.connect("Demo display", ::DemoLink)
    }
}

private class DemoLink(private val listener: LinkListener) : Link {
    override val chunkSize = Sender.BLE_CHUNK_BYTES
    override val chunkDelayMs = Sender.BLE_CHUNK_DELAY_MS
    private val buffer = ArrayList<Byte>()

    override suspend fun open() = Unit
    override fun close() {
        Log.i("DemoLink", "closed")
    }

    override suspend fun write(bytes: ByteArray) {
        buffer += bytes.toList()
        if (buffer.last() != 0x0A.toByte()) return
        val command = String(buffer.toByteArray(), Charsets.ISO_8859_1).trimEnd('\r', '\n')
        Log.i("DemoLink", "${buffer.size} bytes: $command")
        buffer.clear()
        val reply = when {
            command == "y" -> "i=07"
            command.startsWith("i=") -> return
            command == "?" -> "LED Display 64x16p\r\nVERSION: 1.8-2024|max char count = 200/line\r\n" +
                "CPU: ATMega1284P @ 20Mhz\r\n"
            command == "pc" -> (1..4).joinToString("") { "P$it E 05 20 : |Program $it \u00E2 text|\r\n" }
            else -> "-OK !\r\n"
        }
        reply.toByteArray(Charsets.ISO_8859_1).toList().chunked(20).forEach {
            listener.onReceived(it.toByteArray())
        }
    }
}
