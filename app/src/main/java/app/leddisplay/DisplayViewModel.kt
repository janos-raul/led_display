package app.leddisplay

import android.annotation.SuppressLint
import android.app.Application
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Intent
import android.os.PowerManager
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import app.leddisplay.bluetooth.BleLink
import app.leddisplay.bluetooth.BluetoothPermissions
import app.leddisplay.bluetooth.ClassicLink
import app.leddisplay.bluetooth.IncompatibleDeviceException
import app.leddisplay.bluetooth.Link
import app.leddisplay.bluetooth.LinkListener
import app.leddisplay.protocol.Commands
import app.leddisplay.protocol.Outgoing
import app.leddisplay.protocol.Reply
import app.leddisplay.protocol.ReplyParser
import app.leddisplay.protocol.Sender
import app.leddisplay.protocol.TextTarget
import kotlinx.coroutines.Job
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.receiveAsFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.io.IOException

class FoundDevice(val device: BluetoothDevice, val name: String?)

enum class Phase { IDLE, SCANNING, FOUND, CONNECTING, CONNECTED }

data class UiState(
    val ble: Boolean = true,
    val phase: Phase = Phase.IDLE,
    val devices: List<FoundDevice> = emptyList(),
    val connectedName: String = "",
    val brightness: Int = 3,
    val terminal: String = "",
    /** Null after a menu choice that has no text, for example "Line 1 clock". */
    val target: TextTarget? = null,
    val targetLabel: String? = null,
)

/** Something to show once in a dialog. */
enum class Notice { NOTHING_FOUND, NOTHING_PAIRED, SCAN_FAILED, INCOMPATIBLE, CONNECT_FAILED, CONNECTION_LOST }

/** Keeps the connection alive when the screen rotates. */
@SuppressLint("MissingPermission") // The activity asks for permission before calling in.
class DisplayViewModel(app: Application) : AndroidViewModel(app) {
    private val adapter: BluetoothAdapter? =
        app.getSystemService(BluetoothManager::class.java)?.adapter

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state

    private val noticeChannel = Channel<Notice>(Channel.UNLIMITED)
    val notices: Flow<Notice> = noticeChannel.receiveAsFlow()

    private var link: Link? = null
    private var queue: Channel<Outgoing>? = null
    private var connectionJob: Job? = null
    private var backgroundJob: Job? = null
    private val service = Intent(app, ConnectionService::class.java)
    private val wakeLock = app.getSystemService(PowerManager::class.java)
        .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "leddisplay:disconnect")
        .apply { setReferenceCounted(false) }

    val bluetoothAvailable: Boolean get() = adapter != null
    val bluetoothOn: Boolean get() = adapter?.isEnabled == true

    fun setBle(ble: Boolean) {
        if (_state.value.ble == ble) return
        _state.update { it.copy(ble = ble, phase = Phase.IDLE, devices = emptyList()) }
    }

    fun setTarget(target: TextTarget?, label: String) =
        _state.update { it.copy(target = target, targetLabel = label) }

    // --- Finding devices ---

    fun search() {
        if (_state.value.phase !in setOf(Phase.IDLE, Phase.FOUND)) return
        if (_state.value.ble) scanBle() else listPaired()
    }

    private fun listPaired() {
        val devices = adapter?.bondedDevices.orEmpty()
            .filter { it.type != BluetoothDevice.DEVICE_TYPE_LE }
            .map { FoundDevice(it, it.name) }
        showDevices(devices, Notice.NOTHING_PAIRED)
    }

    private fun scanBle() {
        val scanner = adapter?.bluetoothLeScanner
        if (scanner == null) {
            noticeChannel.trySend(Notice.SCAN_FAILED)
            return
        }
        val found = LinkedHashMap<String, FoundDevice>()
        var failed = false
        // Scan callbacks arrive on the main thread, like everything else that touches `found`.
        val callback = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val name = result.scanRecord?.deviceName ?: result.device.name
                val known = found[result.device.address]
                if (known?.name == null) found[result.device.address] = FoundDevice(result.device, name)
            }

            override fun onScanFailed(errorCode: Int) {
                failed = true
            }
        }
        _state.update { it.copy(phase = Phase.SCANNING, devices = emptyList()) }
        viewModelScope.launch {
            val settings = ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build()
            try {
                scanner.startScan(null, settings, callback)
                delay(SCAN_MS)
            } catch (_: IllegalStateException) {
                failed = true // Bluetooth was switched off just now.
            } finally {
                if (bluetoothOn) scanner.stopScan(callback)
            }
            showDevices(
                found.values.sortedBy { it.name == null },
                if (failed) Notice.SCAN_FAILED else Notice.NOTHING_FOUND,
            )
        }
    }

    private fun showDevices(devices: List<FoundDevice>, ifEmpty: Notice) {
        if (devices.isEmpty()) noticeChannel.trySend(ifEmpty)
        _state.update {
            it.copy(phase = if (devices.isEmpty()) Phase.IDLE else Phase.FOUND, devices = devices)
        }
    }

    // --- Connection ---

    fun connect(found: FoundDevice) {
        if (_state.value.phase != Phase.FOUND) return
        val ble = _state.value.ble
        connect(found.name ?: found.device.address) { listener ->
            if (ble) BleLink(getApplication(), found.device, listener)
            else ClassicLink(found.device, listener)
        }
    }

    fun connect(name: String, createLink: (LinkListener) -> Link) {
        if (link != null) return
        val parser = ReplyParser()
        var flushJob: Job? = null
        lateinit var newLink: Link
        val listener = object : LinkListener {
            override fun onReceived(bytes: ByteArray) {
                viewModelScope.launch {
                    if (link !== newLink) return@launch
                    flushJob?.cancel()
                    show(parser.feed(bytes))
                    if (parser.hasPending) {
                        flushJob = viewModelScope.launch {
                            delay(PARTIAL_REPLY_MS)
                            show(parser.flush())
                        }
                    }
                }
            }

            override fun onLost() {
                viewModelScope.launch { if (link === newLink) lost() }
            }
        }
        newLink = createLink(listener)
        link = newLink
        _state.update { it.copy(phase = Phase.CONNECTING, terminal = "") }
        ConnectionService.onAppRemoved = ::disconnect
        try {
            getApplication<Application>().startService(service)
        } catch (_: IllegalStateException) {
            // The app just left the screen. The disconnect in the background still works.
        }

        connectionJob = viewModelScope.launch {
            try {
                newLink.open()
            } catch (e: IOException) {
                closeLink()
                noticeChannel.trySend(
                    if (e is IncompatibleDeviceException) Notice.INCOMPATIBLE else Notice.CONNECT_FAILED,
                )
                return@launch
            }
            val commands = Channel<Outgoing>(Channel.UNLIMITED)
            queue = commands
            _state.update {
                it.copy(phase = Phase.CONNECTED, connectedName = name)
            }
            delay(SYNC_DELAY_MS)
            val sender = Sender(newLink.chunkSize, newLink.chunkDelayMs, newLink::write)
            try {
                sender.send(Outgoing.short(Commands.SYNC))
                for (command in commands) sender.send(command)
            } catch (_: IOException) {
                lost()
            }
        }
    }

    /** Queues a command. Commands go out one by one, in order. */
    fun send(command: Outgoing) {
        val queue = queue ?: return
        // Cleared first: the reply may arrive before trySend returns.
        _state.update { it.copy(terminal = "") }
        queue.trySend(command)
    }

    fun setBrightness(level: Int) {
        _state.update { it.copy(brightness = level) }
        send(Outgoing.short(Commands.brightness(level)))
    }

    fun disconnect() {
        closeLink()
        _state.update { it.copy(terminal = "", target = null, targetLabel = null) }
    }

    /** The module hangs if the app ends while connected, so the connection is not kept for long. */
    fun onBackground() {
        if (link == null) return
        // With the screen off the phone would sleep and the delay would not end.
        wakeLock.acquire(BACKGROUND_MS + 5_000)
        backgroundJob = viewModelScope.launch {
            delay(BACKGROUND_MS)
            if (link != null) {
                closeLink()
                val text = getApplication<Application>().getString(R.string.background_disconnect)
                _state.update { it.copy(terminal = text) }
            }
            wakeLock.release()
        }
    }

    fun onForeground() {
        backgroundJob?.cancel()
        backgroundJob = null
        wakeLock.release()
    }

    private fun lost() {
        closeLink()
        noticeChannel.trySend(Notice.CONNECTION_LOST)
    }

    private fun closeLink() {
        val old = link
        link = null
        queue = null
        old?.close()
        getApplication<Application>().stopService(service)
        connectionJob?.cancel()
        connectionJob = null
        _state.update { it.copy(phase = Phase.IDLE, devices = emptyList(), connectedName = "") }
    }

    private fun show(replies: List<Reply>) = replies.forEach { reply ->
        when (reply) {
            // Only the slider moves. Nothing is sent back to the display.
            is Reply.Brightness -> _state.update { it.copy(brightness = reply.level) }
            is Reply.Text -> _state.update {
                it.copy(terminal = (it.terminal + reply.text).takeLast(MAX_TERMINAL_CHARS))
            }
        }
    }

    override fun onCleared() {
        link?.close()
        link = null
        ConnectionService.onAppRemoved = null
        getApplication<Application>().stopService(service)
        wakeLock.release()
    }

    val scanNeedsLocation: Boolean get() = BluetoothPermissions.scanNeedsLocation()

    private companion object {
        const val SCAN_MS = 2_000L
        const val BACKGROUND_MS = 10_000L
        const val SYNC_DELAY_MS = 500L
        const val PARTIAL_REPLY_MS = 300L
        const val MAX_TERMINAL_CHARS = 20_000
    }
}
