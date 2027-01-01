package app.leddisplay

import android.bluetooth.BluetoothAdapter
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.text.InputFilter
import android.view.inputmethod.InputMethodManager
import android.widget.EditText
import android.widget.Toast
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.viewModels
import androidx.activity.addCallback
import androidx.activity.SystemBarStyle
import androidx.annotation.StringRes
import androidx.appcompat.app.AppCompatActivity
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.children
import androidx.core.view.isVisible
import androidx.core.view.updatePadding
import androidx.core.widget.doAfterTextChanged
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.lifecycleScope
import androidx.lifecycle.repeatOnLifecycle
import app.leddisplay.bluetooth.BluetoothPermissions
import app.leddisplay.databinding.ActivityMainBinding
import app.leddisplay.databinding.EmojiButtonBinding
import app.leddisplay.protocol.Commands
import app.leddisplay.protocol.Direction
import app.leddisplay.protocol.DisplayLine
import app.leddisplay.protocol.DisplayText
import app.leddisplay.protocol.Framing
import app.leddisplay.protocol.LineFunction
import app.leddisplay.protocol.Outgoing
import app.leddisplay.protocol.Symbol
import app.leddisplay.protocol.TextTarget
import com.google.android.material.dialog.MaterialAlertDialogBuilder
import com.google.android.material.slider.Slider
import kotlinx.coroutines.launch
import java.util.Calendar

open class MainActivity : AppCompatActivity() {
    protected val model: DisplayViewModel by viewModels()
    private lateinit var ui: ActivityMainBinding
    private var toast: Toast? = null

    private val askPermissions =
        registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
            if (BluetoothPermissions.missing(this, model.state.value.ble).isEmpty()) {
                scan()
            } else {
                message(R.string.permission_title, getString(
                    if (model.scanNeedsLocation) R.string.permission_location_denied
                    else R.string.permission_bluetooth_denied,
                ))
            }
        }

    private val askBluetoothOn =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) {
            if (model.bluetoothOn) scan()
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(
            SystemBarStyle.dark(Color.TRANSPARENT),
            SystemBarStyle.dark(Color.TRANSPARENT),
        )
        super.onCreate(savedInstanceState)
        ui = ActivityMainBinding.inflate(layoutInflater)
        setContentView(ui.root)
        ViewCompat.setOnApplyWindowInsetsListener(ui.root) { view, insets ->
            val bars = insets.getInsets(
                WindowInsetsCompat.Type.systemBars() or
                    WindowInsetsCompat.Type.displayCutout() or
                    WindowInsetsCompat.Type.ime(),
            )
            view.updatePadding(bars.left, bars.top, bars.right, bars.bottom)
            // While typing, only what belongs to the text stays on the screen.
            val typing = insets.isVisible(WindowInsetsCompat.Type.ime())
            ui.connectionCard.isVisible = !typing
            ui.controlsCard.isVisible = !typing
            WindowInsetsCompat.CONSUMED
        }

        setUpConnectionButtons()
        setUpCommandButtons()
        setUpBrightness()
        ui.text.doAfterTextChanged { showCounter() }
        onBackPressedDispatcher.addCallback(this) { quit() }

        lifecycleScope.launch {
            repeatOnLifecycle(Lifecycle.State.STARTED) {
                launch { model.state.collect(::render) }
                launch { model.notices.collect(::show) }
            }
        }
    }

    override fun onPostCreate(savedInstanceState: Bundle?) {
        super.onPostCreate(savedInstanceState)
        // Only now, so that text restored after a rotation is never cut.
        ui.text.filters = textFilters()
        showCounter()
    }

    private fun textFilters() = arrayOf<InputFilter>(
        DisplayTextFilter({ model.state.value.target }) { problem ->
            when (problem) {
                DisplayText.Problem.UNSUPPORTED -> toast(R.string.unsupported_char)
                DisplayText.Problem.TOO_LONG -> toast(R.string.text_full)
            }
        },
    )

    // --- Connection ---

    private fun setUpConnectionButtons() {
        ui.scan.setOnClickListener { scan() }
        ui.connect.setOnClickListener {
            val devices = model.state.value.devices
            val names = devices.map {
                it.name ?: getString(R.string.unknown_device, it.device.address)
            }
            choose(R.string.select_device, names) { model.connect(devices[it]) }
        }
        ui.disconnect.setOnClickListener {
            model.disconnect()
            ui.text.setText(R.string.default_text)
        }
        ui.bleSwitch.setOnCheckedChangeListener { _, checked -> model.setBle(checked) }
        ui.quit.setOnClickListener { quit() }
        ui.help.setOnClickListener { help() }
    }

    private fun scan() {
        if (!model.bluetoothAvailable) {
            message(R.string.connection_error, getString(R.string.no_bluetooth))
            return
        }
        val missing = BluetoothPermissions.missing(this, model.state.value.ble)
        when {
            missing.isEmpty() ->
                if (model.bluetoothOn) model.search()
                else askBluetoothOn.launch(Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE))
            // Only BLE on Android 7-11 gets here with the location permission.
            model.scanNeedsLocation -> MaterialAlertDialogBuilder(this)
                .setTitle(R.string.permission_title)
                .setMessage(R.string.permission_location_why)
                .setPositiveButton(R.string.next) { _, _ -> askPermissions.launch(missing.toTypedArray()) }
                .setNegativeButton(R.string.cancel, null)
                .show()
            else -> askPermissions.launch(missing.toTypedArray())
        }
    }

    override fun onStart() {
        super.onStart()
        model.onForeground()
    }

    override fun onStop() {
        super.onStop()
        // Turning the phone also stops the activity, but it comes right back.
        if (!isChangingConfigurations) model.onBackground()
    }

    private fun quit() {
        model.disconnect()
        finishAndRemoveTask()
    }

    // --- Commands ---

    private fun setUpCommandButtons() {
        ui.clear.setOnClickListener { model.send(Outgoing.short(Commands.CLEAR)) }
        ui.test.setOnClickListener { model.send(Outgoing.short(Commands.TEST)) }
        ui.reset.setOnClickListener { model.send(Outgoing.short(Commands.RESET)) }
        ui.readProgram.setOnClickListener { model.send(Outgoing.short(Commands.READ_PROGRAMS)) }
        ui.info.setOnClickListener {
            choose(R.string.device_information, R.array.info_items) { info(it) }
        }
        ui.program.setOnClickListener {
            choose(R.string.select_program, R.array.program_items) { program(it) }
        }
        ui.device.setOnClickListener {
            choose(R.string.configure_device, R.array.device_items) { device(it) }
        }
        ui.target.setOnClickListener {
            choose(R.string.select_line, R.array.line_items) {
                val line = DisplayLine.entries[it / 3]
                val target = when (it % 3) {
                    0 -> TextTarget.Scroll(line, Direction.RIGHT)
                    1 -> TextTarget.Scroll(line, Direction.LEFT)
                    else -> TextTarget.Static(line)
                }
                selectTarget(target, resources.getStringArray(R.array.line_items)[it])
            }
        }
        ui.send.setOnClickListener { sendText() }
        ui.emoji.setOnClickListener { ui.emojiRow.isVisible = !ui.emojiRow.isVisible }
        val names = resources.getStringArray(R.array.insert_emoji)
        for (symbol in Symbol.entries) {
            val button = EmojiButtonBinding.inflate(layoutInflater, ui.emojiRow, true).root
            button.text = symbol.text
            button.contentDescription = names[symbol.ordinal]
            button.setOnClickListener { insert(symbol.text) }
        }
    }

    private fun insert(symbol: String) {
        val start = minOf(ui.text.selectionStart, ui.text.selectionEnd).coerceAtLeast(0)
        val end = maxOf(ui.text.selectionStart, ui.text.selectionEnd).coerceAtLeast(start)
        ui.text.text.replace(start, end, symbol)
    }

    private fun selectTarget(target: TextTarget, label: String) {
        model.setTarget(target, label)
    }

    private fun info(item: Int) {
        when (item) {
            0 -> model.send(Outgoing.short(Commands.INFO))
            1 -> message(R.string.about_title, getString(R.string.about_text))
            2 -> customCommand()
            3 -> openLink(WEBSITE)
        }
    }

    private fun help() {
        val version = packageManager.getPackageInfo(packageName, 0).versionName
        MaterialAlertDialogBuilder(this)
            .setTitle(getString(R.string.help_title, version))
            .setMessage(getText(R.string.help_text))
            .setPositiveButton(R.string.ok, null)
            .setNegativeButton(R.string.website) { _, _ -> openLink(WEBSITE) }
            .setNeutralButton(R.string.github) { _, _ -> openLink(GITHUB) }
            .show()
    }

    private fun openLink(url: String) = try {
        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
    } catch (_: ActivityNotFoundException) {
        message(R.string.app_name, url)
    }

    private fun program(item: Int) {
        if (item == 8) {
            val now = Calendar.getInstance()
            model.send(Outgoing.short(Commands.setTime(
                now[Calendar.HOUR_OF_DAY], now[Calendar.MINUTE], now[Calendar.SECOND],
                now[Calendar.DAY_OF_MONTH], now[Calendar.MONTH] + 1, now[Calendar.YEAR],
            )))
            return
        }
        val number = item / 2 + 1
        if (item % 2 == 0) {
            selectTarget(TextTarget.Program(number), getString(R.string.program_enabled, number))
        } else {
            model.send(Outgoing.short(Commands.disableProgram(number)))
            model.setTarget(null, getString(R.string.program_disabled, number))
        }
    }

    private fun device(item: Int) {
        val command = when (item) {
            0 -> Commands.lineFunction(1, LineFunction.CLOCK)
            1 -> Commands.lineFunction(1, LineFunction.DATE)
            2 -> Commands.lineFunction(1, LineFunction.TEMPERATURE)
            3 -> Commands.lineFunction(2, LineFunction.CLOCK)
            4 -> Commands.lineFunction(2, LineFunction.DATE)
            5 -> Commands.lineFunction(2, LineFunction.TEMPERATURE)
            6 -> Commands.lineFunction(1, LineFunction.EFFECT)
            7 -> Commands.lineFunction(1, LineFunction.INVERT)
            8 -> Commands.lineFunction(2, LineFunction.EFFECT)
            9 -> Commands.lineFunction(2, LineFunction.INVERT)
            10 -> Commands.SUMMER_TIME
            11 -> Commands.WINTER_TIME
            else -> Commands.VISUALIZATION
        }
        model.send(Outgoing.short(command))
        model.setTarget(null, resources.getStringArray(R.array.device_selected)[item])
    }

    private fun customCommand() {
        val input = EditText(this).apply {
            isSingleLine = true
            filters = arrayOf(SupportedCharsFilter(
                { Framing.MAX_BODY_BYTES },
                { toast(R.string.unsupported_char) },
                { toast(getString(R.string.text_limit, Framing.MAX_BODY_BYTES)) },
            ))
        }
        MaterialAlertDialogBuilder(this)
            .setTitle(R.string.custom_command)
            .setView(input)
            .setPositiveButton(R.string.ok) { _, _ ->
                val command = input.text.toString()
                // It may be a text command, so it gets the long pause.
                if (command.isNotEmpty()) model.send(Outgoing.text(command))
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    private fun sendText() {
        hideKeyboard()
        val target = model.state.value.target
        if (target == null) {
            message(R.string.message_error, getString(R.string.select_line_first))
            return
        }
        val text = ui.text.text.toString()
        val limits = target.lengthRange
        val length = DisplayText.length(text)
        if (length < limits.first) {
            message(R.string.length_error, getString(R.string.too_short, length, limits.first))
            return
        }
        if (length > limits.last) {
            message(R.string.length_error, getString(R.string.too_long, length, limits.last))
            return
        }
        if (!DisplayText.fits(text, target)) {
            message(R.string.length_error, getString(R.string.too_many_symbols))
            return
        }
        val speed = number(ui.speed, Commands.SPEED_RANGE, 20, R.string.speed_range,
            needed = target !is TextTarget.Static) ?: return
        val duration = number(ui.duration, Commands.DURATION_RANGE, 5, R.string.duration_range,
            needed = target is TextTarget.Program) ?: return
        model.send(Outgoing.text(
            Commands.text(target, text, speed, duration), symbols = true,
        ))
    }

    /** Null if the value is out of range. The field is then reset and nothing is sent. */
    private fun number(
        field: EditText, range: IntRange, default: Int, @StringRes error: Int, needed: Boolean,
    ): Int? {
        val value = field.text.toString().toIntOrNull()
        if (value != null && value in range) return value
        if (!needed) return default
        field.setText(default.toString())
        message(R.string.message_error, getString(error, range.first, range.last, default))
        return null
    }

    // --- Brightness ---

    private var draggingBrightness = false

    private fun setUpBrightness() {
        ui.brightness.addOnSliderTouchListener(object : Slider.OnSliderTouchListener {
            override fun onStartTrackingTouch(slider: Slider) {
                draggingBrightness = true
            }

            override fun onStopTrackingTouch(slider: Slider) {
                draggingBrightness = false
                model.setBrightness(slider.value.toInt())
            }
        })
        ui.brightness.addOnChangeListener { _, value, fromUser ->
            showBrightness(value.toInt())
            // Keyboard and accessibility steps. Values from the display are not fromUser.
            if (fromUser && !draggingBrightness) model.setBrightness(value.toInt())
        }
    }

    private fun showBrightness(value: Int) {
        val color = when {
            value <= 5 -> R.color.green
            value <= 10 -> R.color.amber
            else -> R.color.red
        }
        val enabled = ui.brightness.isEnabled
        val tint = ColorStateList.valueOf(getColor(if (enabled) color else R.color.outline))
        ui.brightness.trackActiveTintList = tint
        ui.brightness.thumbTintList = tint
        ui.brightnessLabel.text = getString(R.string.brightness_value, value)
    }

    // --- Showing state ---

    private fun render(state: UiState) = with(ui) {
        val connected = state.phase == Phase.CONNECTED
        val free = state.phase == Phase.IDLE || state.phase == Phase.FOUND
        listOf(
            info, clear, readProgram, program, test, reset, device, target,
            brightness, speed, duration, text, send, emoji,
        ).forEach { it.isEnabled = connected }
        emojiRow.children.forEach { it.isEnabled = connected }
        scan.isEnabled = free
        bleSwitch.isEnabled = free
        connect.isEnabled = state.phase == Phase.FOUND
        disconnect.isEnabled = connected || state.phase == Phase.CONNECTING

        bleSwitch.isChecked = state.ble
        bleSwitch.setText(if (state.ble) R.string.ble_on else R.string.ble_off)
        bleSwitch.setTextColor(getColor(if (state.ble) R.color.green else R.color.text))

        status.text = when (state.phase) {
            Phase.IDLE -> getString(R.string.not_connected)
            Phase.SCANNING -> getString(R.string.scanning)
            Phase.FOUND -> getString(if (state.ble) R.string.found else R.string.select_device)
            Phase.CONNECTING -> getString(R.string.connecting)
            Phase.CONNECTED -> getString(R.string.connected_to, state.connectedName)
        }
        status.setTextColor(getColor(if (state.phase == Phase.IDLE) R.color.red else R.color.green))

        target.text = state.targetLabel ?: getString(R.string.select_line)
        // Do not fight with the finger while it is dragging.
        if (!draggingBrightness) brightness.value = state.brightness.toFloat()
        showBrightness(brightness.value.toInt())
        if (terminal.text.toString() != state.terminal) {
            terminal.text = state.terminal
            // Long answers (info, programs) may start below the visible part.
            if (state.terminal.trim().contains('\n')) {
                scroll.post { scroll.smoothScrollTo(0, terminal.bottom) }
            }
        }
        showCounter()
    }

    private fun showCounter() {
        val limits = model.state.value.target?.lengthRange ?: 1..TextTarget.MAX_LENGTH
        val text = ui.text.text.toString()
        val length = DisplayText.length(text)
        ui.smileyHint.isVisible = "??" in text
        ui.counter.text =
            if (limits.first > 1) getString(R.string.counter_min, length, limits.last, limits.first)
            else getString(R.string.counter, length, limits.last)
        ui.counter.setTextColor(getColor(if (length in limits) R.color.text_dim else R.color.red))
    }

    private fun show(notice: Notice) = when (notice) {
        Notice.NOTHING_FOUND -> message(R.string.connection_error, getString(
            if (model.scanNeedsLocation) R.string.nothing_found_location else R.string.nothing_found,
        ))
        Notice.NOTHING_PAIRED -> message(R.string.connection_error, getString(R.string.nothing_paired))
        Notice.SCAN_FAILED -> message(R.string.connection_error, getString(R.string.scan_failed))
        Notice.INCOMPATIBLE -> message(R.string.connection_error, getString(R.string.incompatible))
        Notice.CONNECT_FAILED -> message(R.string.connection_error, getString(R.string.connect_failed))
        Notice.CONNECTION_LOST -> message(R.string.connection_error, getString(R.string.connection_lost))
    }

    // --- Small helpers ---

    private fun choose(@StringRes title: Int, itemsArray: Int, onPick: (Int) -> Unit) =
        choose(title, resources.getStringArray(itemsArray).toList(), onPick)

    private fun choose(@StringRes title: Int, items: List<String>, onPick: (Int) -> Unit) {
        MaterialAlertDialogBuilder(this)
            .setTitle(title)
            .setItems(items.toTypedArray()) { _, index -> onPick(index) }
            .show()
    }

    private fun message(@StringRes title: Int, text: String) {
        MaterialAlertDialogBuilder(this).setTitle(title).setMessage(text)
            .setPositiveButton(R.string.ok, null).show()
    }

    private fun toast(@StringRes text: Int) = toast(getString(text))

    private fun toast(text: String) {
        toast?.cancel()
        toast = Toast.makeText(this, text, Toast.LENGTH_LONG).also { it.show() }
    }

    private fun hideKeyboard() {
        getSystemService(InputMethodManager::class.java)
            .hideSoftInputFromWindow(ui.text.windowToken, 0)
        ui.text.clearFocus()
    }

    private companion object {
        const val WEBSITE = "https://janos-raul.github.io/led_display/"
        const val GITHUB = "https://github.com/janos-raul/led_display"
    }
}
