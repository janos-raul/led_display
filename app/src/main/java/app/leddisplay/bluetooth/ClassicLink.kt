package app.leddisplay.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.IOException
import java.util.UUID
import kotlin.concurrent.thread

/** Classic Bluetooth serial port (SPP) to an already paired module. */
@SuppressLint("MissingPermission") // The activity asks for permission before any connection.
class ClassicLink(
    private val device: BluetoothDevice,
    private val listener: LinkListener,
) : Link {
    override val chunkSize = Int.MAX_VALUE
    override val chunkDelayMs = 0L

    @Volatile private var socket: BluetoothSocket? = null
    @Volatile private var closed = false

    override suspend fun open() = withContext(Dispatchers.IO) {
        val socket = device.createRfcommSocketToServiceRecord(SPP)
        this@ClassicLink.socket = socket
        try {
            if (closed) throw IOException("Disconnected")
            socket.connect()
        } catch (e: IOException) {
            close()
            throw e
        }
        thread(name = "spp-read", isDaemon = true) { readLoop(socket) }
        Unit
    }

    override suspend fun write(bytes: ByteArray) = withContext(Dispatchers.IO) {
        val stream = socket?.outputStream ?: throw IOException("Not connected")
        stream.write(bytes)
        stream.flush()
    }

    override fun close() {
        closed = true
        try {
            socket?.close()
        } catch (_: IOException) {
            // Nothing left to release.
        }
        socket = null
    }

    private fun readLoop(socket: BluetoothSocket) {
        val buffer = ByteArray(256)
        try {
            while (true) {
                val count = socket.inputStream.read(buffer)
                if (count < 0) break
                listener.onReceived(buffer.copyOf(count))
            }
        } catch (_: IOException) {
            // Closed by us or by the other side, handled below.
        }
        if (!closed) listener.onLost()
    }

    private companion object {
        val SPP: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    }
}
