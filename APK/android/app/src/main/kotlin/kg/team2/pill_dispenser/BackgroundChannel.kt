package kg.team2.pill_dispenser

import android.annotation.SuppressLint
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Dart <-> Android bridge for background reminders:
 * foreground service, exact alarm, battery optimisation.
 */
object BackgroundChannel {
    private const val NAME = "kg.team2.pill_dispenser/background"
    private var channel: MethodChannel? = null

    fun attach(context: Context, engine: FlutterEngine) {
        val ch = MethodChannel(engine.dartExecutor.binaryMessenger, NAME)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "startService" -> {
                        KeepAliveService.start(
                            context,
                            call.argument<String>("title") ?: "",
                            call.argument<String>("text") ?: "",
                        )
                        result.success(null)
                    }
                    "stopService" -> {
                        KeepAliveService.stop(context)
                        result.success(null)
                    }
                    "scheduleAlarm" -> {
                        scheduleAlarm(context, call.argument<Number>("atMillis")!!.toLong())
                        result.success(null)
                    }
                    "cancelAlarm" -> {
                        alarmManager(context).cancel(alarmIntent(context))
                        result.success(null)
                    }
                    "canScheduleExactAlarms" -> result.success(canExact(context))
                    "isIgnoringBatteryOptimizations" -> {
                        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(context.packageName))
                    }
                    "requestIgnoreBatteryOptimizations" -> {
                        requestIgnoreBatteryOptimizations(context)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("BACKGROUND", e.message, null)
            }
        }
    }

    /** Called by [ReminderAlarmReceiver]: lets Dart send due reminders. */
    fun notifyAlarm() {
        Handler(Looper.getMainLooper()).post { channel?.invokeMethod("onAlarm", null) }
    }

    private fun alarmManager(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, ReminderAlarmReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun canExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager(context).canScheduleExactAlarms()

    @SuppressLint("MissingPermission")
    private fun scheduleAlarm(context: Context, atMillis: Long) {
        val am = alarmManager(context)
        val pi = alarmIntent(context)
        if (canExact(context)) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, pi)
        } else {
            // Without the exact-alarm permission Android may deliver this a bit late.
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, pi)
        }
    }

    @SuppressLint("BatteryLife")
    private fun requestIgnoreBatteryOptimizations(context: Context) {
        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
            .setData(Uri.parse("package:${context.packageName}"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }
}
