package kg.team2.pill_dispenser

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager

/**
 * Fires at dose time. Keeps the CPU awake long enough for Dart to reconnect
 * to the dispenser and send REMIND, and makes sure the engine is running.
 */
class ReminderAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "PillDispenser:reminder").acquire(60_000L)
        App.engine(context)
        KeepAliveService.ensureRunning(context)
        BackgroundChannel.notifyAlarm()
    }
}

/** After a reboot or app update, starting the process is enough: Dart reschedules. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        App.engine(context)
    }
}
