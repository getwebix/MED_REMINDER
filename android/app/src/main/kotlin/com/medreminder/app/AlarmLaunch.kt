package com.medreminder.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.View
import android.view.WindowManager
import org.json.JSONArray
import org.json.JSONObject

// Opens the medicine alarm screen at the dose time even while another app is in
// front. Android only lets an app do that with the "Display over other apps"
// permission. The dose notification itself is still posted by the notification
// plugin; this is a second, exact alarm for the same minute, kept in step by
// the Dart side (replace / cancelDose) and restored after a restart.
object AlarmLaunch {
    private const val PREFS = "alarm_launch"
    private const val KEY = "entries"
    const val ACTION = "com.medreminder.app.ALARM_LAUNCH"

    // Android allows 500 alarms per app and the notification plugin uses up to 300.
    private const val MAX_ENTRIES = 100

    // A late alarm (phone was off) is not shown as if it were now.
    private const val MAX_LATE_MS = 5 * 60 * 1000L

    data class Entry(val id: Int, val at: Long, val payload: String, val test: Boolean) {
        val doseId: String? get() = field("doseId")
        val profileId: String? get() = field("profileId")

        private fun field(name: String): String? = try {
            JSONObject(payload).optString(name).ifEmpty { null }
        } catch (e: Exception) {
            null
        }
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun load(context: Context): List<Entry> {
        val raw = prefs(context).getString(KEY, null) ?: return emptyList()
        return try {
            val array = JSONArray(raw)
            (0 until array.length()).map {
                val o = array.getJSONObject(it)
                Entry(o.getInt("id"), o.getLong("at"), o.getString("payload"), o.optBoolean("test"))
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun save(context: Context, entries: List<Entry>) {
        val array = JSONArray()
        for (e in entries) {
            array.put(
                JSONObject().put("id", e.id).put("at", e.at)
                    .put("payload", e.payload).put("test", e.test)
            )
        }
        prefs(context).edit().putString(KEY, array.toString()).apply()
    }

    private fun pendingIntent(context: Context, id: Int): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            id,
            Intent(context, AlarmLaunchReceiver::class.java).setAction(ACTION).putExtra("id", id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private fun set(context: Context, entry: Entry) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = pendingIntent(context, entry.id)
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()
        if (exact) {
            // An alarm clock alarm, like a clock app's: phones that line
            // ordinary alarms up with their own (Xiaomi: about a minute late)
            // leave these on the minute.
            val show = PendingIntent.getActivity(
                context,
                entry.id,
                Intent(context, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            manager.setAlarmClock(AlarmManager.AlarmClockInfo(entry.at, show), pending)
        } else {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, entry.at, pending)
        }
    }

    private fun unset(context: Context, id: Int) {
        (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .cancel(pendingIntent(context, id))
    }

    // The newest plan. Entries of profiles that could not be read, and the test
    // reminder, stay as they are.
    fun replace(context: Context, incoming: List<Entry>, keepProfiles: Set<String>) {
        val old = load(context)
        val kept = old.filter { it.test || (it.profileId != null && it.profileId in keepProfiles) }
        val now = System.currentTimeMillis()
        val next = (kept + incoming.filter { e -> kept.none { it.id == e.id } })
            .filter { it.at > now }
            .sortedBy { it.at }
            .take(MAX_ENTRIES)
        for (e in old) if (next.none { it.id == e.id }) unset(context, e.id)
        for (e in next) set(context, e)
        save(context, next)
        android.util.Log.i(
            "AlarmLaunch",
            "replace: ${incoming.size} in, ${next.size} set, first in ${incoming.minOfOrNull { it.at }}, first set ${next.firstOrNull()?.at}"
        )
    }

    fun add(context: Context, entry: Entry) {
        val others = load(context).filter { it.id != entry.id }
        set(context, entry)
        save(context, others + entry)
    }

    fun addTest(context: Context, entry: Entry) {
        val others = load(context).filter { !it.test }
        for (e in load(context)) if (e.test) unset(context, e.id)
        val next = others + entry.copy(test = true)
        set(context, entry)
        save(context, next)
    }

    fun cancelDose(context: Context, doseId: String) {
        val all = load(context)
        for (e in all) if (e.doseId == doseId) unset(context, e.id)
        save(context, all.filter { it.doseId != doseId })
    }

    // After a restart or an app update every alarm is gone from the system.
    fun restore(context: Context) {
        val now = System.currentTimeMillis()
        val future = load(context).filter { it.at > now }
        save(context, future)
        for (e in future) set(context, e)
    }

    fun canDrawOverContext(context: Context): Boolean = Settings.canDrawOverlays(context)

    // The Dart side keeps a list of doses that were answered from a
    // notification button but not yet written to the database.
    private fun answered(context: Context, doseId: String?): Boolean {
        if (doseId == null) return false
        val flutter = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val queue = flutter.getString("flutter.reminder_actions_v1", null) ?: return false
        return queue.contains("\\\"doseId\\\":\\\"$doseId\\\"") ||
            queue.contains("\"doseId\":\"$doseId\"")
    }

    private fun notificationOnly(context: Context): Boolean =
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getBoolean("flutter.dose_alarm_style_notification_only", false)

    // Set by the Dart side when the dose notification is silent and the sound
    // comes from AlarmSoundService (exact alarms allowed).
    private fun ownSound(context: Context): Boolean =
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getBoolean("flutter.alarm_own_sound", false)

    fun fire(context: Context, id: Int, done: () -> Unit) {
        val entry = load(context).firstOrNull { it.id == id }
        if (entry == null) {
            done()
            return
        }
        save(context, load(context).filter { it.id != id })
        val late = System.currentTimeMillis() - entry.at > MAX_LATE_MS
        if (late || notificationOnly(context) || answered(context, entry.doseId)) {
            done()
            return
        }
        if (ownSound(context)) AlarmSoundService.start(context, entry.id)
        if (!Settings.canDrawOverlays(context)) {
            done()
            return
        }
        launch(context, entry, done)
    }

    // From Android 15 a background app may start an activity only while it has a
    // visible overlay window, so a one-pixel one is shown for a moment.
    private fun launch(context: Context, entry: Entry, done: () -> Unit) {
        val intent = Intent(context, MainActivity::class.java)
            .setAction("SELECT_NOTIFICATION")
            .putExtra("notificationId", entry.id)
            .putExtra("payload", entry.payload)
            .putExtra("fromOverlay", true)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val windows = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val marker = View(context)
        var added = false
        try {
            windows.addView(
                marker,
                WindowManager.LayoutParams(
                    1, 1,
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
                    PixelFormat.TRANSLUCENT
                )
            )
            added = true
        } catch (e: Exception) {
            // Still try: older Android versions do not need the marker.
        }
        try {
            context.startActivity(intent)
        } catch (e: Exception) {
            // The notification is already on screen; nothing more to do.
        }
        Handler(Looper.getMainLooper()).postDelayed({
            if (added) {
                try {
                    windows.removeView(marker)
                } catch (e: Exception) {
                }
            }
            done()
        }, 3000L)
    }
}

class AlarmLaunchReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != AlarmLaunch.ACTION) return
        val pending = goAsync()
        AlarmLaunch.fire(context.applicationContext, intent.getIntExtra("id", 0)) {
            pending.finish()
        }
    }
}

class AlarmLaunchBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        AlarmLaunch.restore(context.applicationContext)
    }
}
