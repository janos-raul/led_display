package app.leddisplay.bluetooth

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import java.io.IOException

/** An open connection to a display, BLE or classic. */
interface Link {
    val chunkSize: Int
    val chunkDelayMs: Long

    /** Suspends until commands can be sent. Throws [IOException] on failure. */
    suspend fun open()

    /** Suspends until the write has completed. */
    suspend fun write(bytes: ByteArray)

    fun close()
}

interface LinkListener {
    /** May be called on any thread. */
    fun onReceived(bytes: ByteArray)

    /** The connection was lost after it had been open. May be called on any thread. */
    fun onLost()
}

class IncompatibleDeviceException : IOException("FFE0/FFE1 not found")

object BluetoothPermissions {
    /** What has to be asked at run time. Location only for BLE scans on Android 7-11. */
    fun required(ble: Boolean, sdk: Int = Build.VERSION.SDK_INT): List<String> = when {
        sdk >= Build.VERSION_CODES.S && ble ->
            listOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        sdk >= Build.VERSION_CODES.S -> listOf(Manifest.permission.BLUETOOTH_CONNECT)
        ble -> listOf(Manifest.permission.ACCESS_FINE_LOCATION)
        else -> emptyList()
    }

    fun scanNeedsLocation(sdk: Int = Build.VERSION.SDK_INT) = sdk < Build.VERSION_CODES.S

    fun missing(context: Context, ble: Boolean): List<String> = required(ble).filter {
        ContextCompat.checkSelfPermission(context, it) != PackageManager.PERMISSION_GRANTED
    }
}
