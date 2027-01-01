package app.leddisplay

import android.app.Service
import android.content.Intent
import android.os.IBinder

/**
 * Runs while connected, only to notice that the app is swiped away. Without a disconnect the
 * Bluetooth module of the display hangs on the next connection. It also keeps Android from
 * freezing the app before the disconnect in the background.
 */
class ConnectionService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_NOT_STICKY

    override fun onTaskRemoved(rootIntent: Intent?) {
        onAppRemoved?.invoke()
        stopSelf()
    }

    companion object {
        /** Called on the main thread. */
        var onAppRemoved: (() -> Unit)? = null
    }
}
