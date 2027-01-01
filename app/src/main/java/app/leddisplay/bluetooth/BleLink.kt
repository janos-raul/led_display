package app.leddisplay.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothStatusCodes
import android.content.Context
import android.os.Build
import app.leddisplay.protocol.Sender
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.withTimeout
import java.io.IOException
import java.util.UUID

/** HM-10 style serial module: service FFE0, characteristic FFE1. */
@SuppressLint("MissingPermission") // The activity asks for permission before any connection.
class BleLink(
    private val context: Context,
    private val device: BluetoothDevice,
    private val listener: LinkListener,
) : Link {
    override val chunkSize = Sender.BLE_CHUNK_BYTES
    override val chunkDelayMs = Sender.BLE_CHUNK_DELAY_MS

    private val ready = CompletableDeferred<Unit>()

    @Volatile private var gatt: BluetoothGatt? = null
    @Volatile private var characteristic: BluetoothGattCharacteristic? = null
    @Volatile private var pendingWrite: CompletableDeferred<Unit>? = null
    @Volatile private var closed = false

    override suspend fun open() {
        try {
            gatt = device.connectGatt(context, false, callback, BluetoothDevice.TRANSPORT_LE)
                ?: throw IOException("Bluetooth not available")
            withTimeout(CONNECT_TIMEOUT_MS) { ready.await() }
        } catch (e: TimeoutCancellationException) {
            throw IOException("No answer from the device", e)
        }
    }

    override suspend fun write(bytes: ByteArray) {
        val gatt = gatt ?: throw IOException("Not connected")
        val target = characteristic ?: throw IOException("Not connected")
        val done = CompletableDeferred<Unit>()
        pendingWrite = done
        try {
            if (closed) throw IOException("Not connected")
            if (!startWrite(gatt, target, bytes)) throw IOException("Write refused")
            withTimeout(WRITE_TIMEOUT_MS) { done.await() }
        } catch (e: TimeoutCancellationException) {
            throw IOException("Write timed out", e)
        } finally {
            pendingWrite = null
        }
    }

    override fun close() {
        closed = true
        fail(IOException("Disconnected"))
        gatt?.run {
            disconnect()
            close()
        }
        gatt = null
    }

    private fun startWrite(
        gatt: BluetoothGatt,
        target: BluetoothGattCharacteristic,
        bytes: ByteArray,
    ): Boolean {
        val type = if (target.properties and BluetoothGattCharacteristic.PROPERTY_WRITE != 0) {
            BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
        } else {
            BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            return gatt.writeCharacteristic(target, bytes, type) == BluetoothStatusCodes.SUCCESS
        }
        target.writeType = type
        @Suppress("DEPRECATION")
        target.value = bytes
        @Suppress("DEPRECATION")
        return gatt.writeCharacteristic(target)
    }

    private fun enableNotifications(gatt: BluetoothGatt, target: BluetoothGattCharacteristic) {
        if (!gatt.setCharacteristicNotification(target, true)) {
            fail(IOException("Notifications refused"))
            return
        }
        // Some clones have no such descriptor and always notify.
        val config = target.getDescriptor(CLIENT_CONFIG)
        if (config == null) {
            ready.complete(Unit)
            return
        }
        val value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
        val started = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            gatt.writeDescriptor(config, value) == BluetoothStatusCodes.SUCCESS
        } else {
            @Suppress("DEPRECATION")
            config.value = value
            @Suppress("DEPRECATION")
            gatt.writeDescriptor(config)
        }
        if (!started) fail(IOException("Notifications refused"))
    }

    private fun fail(error: IOException) {
        ready.completeExceptionally(error)
        pendingWrite?.completeExceptionally(error)
    }

    private val callback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
            if (closed) return
            if (status == BluetoothGatt.GATT_SUCCESS && newState == BluetoothProfile.STATE_CONNECTED) {
                if (!gatt.discoverServices()) fail(IOException("Service discovery failed"))
            } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                val wasOpen = ready.isCompleted
                fail(IOException("Connection failed (status $status)"))
                if (wasOpen) listener.onLost()
            }
        }

        override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
            if (status != BluetoothGatt.GATT_SUCCESS) {
                fail(IOException("Service discovery failed (status $status)"))
                return
            }
            val target = gatt.getService(SERVICE)?.getCharacteristic(CHARACTERISTIC)
            if (target == null) {
                fail(IncompatibleDeviceException())
                return
            }
            characteristic = target
            enableNotifications(gatt, target)
        }

        override fun onDescriptorWrite(gatt: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int) {
            if (status == BluetoothGatt.GATT_SUCCESS) ready.complete(Unit)
            else fail(IOException("Notifications refused (status $status)"))
        }

        override fun onCharacteristicWrite(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
            status: Int,
        ) {
            if (status == BluetoothGatt.GATT_SUCCESS) pendingWrite?.complete(Unit)
            else pendingWrite?.completeExceptionally(IOException("Write failed (status $status)"))
        }

        override fun onCharacteristicChanged(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
            value: ByteArray,
        ) = listener.onReceived(value)

        @Deprecated("Used by Android 12 and older")
        @Suppress("DEPRECATION")
        override fun onCharacteristicChanged(
            gatt: BluetoothGatt,
            characteristic: BluetoothGattCharacteristic,
        ) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                characteristic.value?.let { listener.onReceived(it.copyOf()) }
            }
        }
    }

    private companion object {
        val SERVICE: UUID = UUID.fromString("0000FFE0-0000-1000-8000-00805F9B34FB")
        val CHARACTERISTIC: UUID = UUID.fromString("0000FFE1-0000-1000-8000-00805F9B34FB")
        val CLIENT_CONFIG: UUID = UUID.fromString("00002902-0000-1000-8000-00805F9B34FB")
        const val CONNECT_TIMEOUT_MS = 15_000L
        const val WRITE_TIMEOUT_MS = 5_000L
    }
}
