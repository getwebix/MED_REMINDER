package com.medreminder.app

import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.lifecycle.Lifecycle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity is required by local_auth (biometric app lock, M13 step 6).
//
// M21 step 4: the "recent apps" screen must not show health data. While the
// app is not in front, the window is marked secure, so the system draws a blank
// thumbnail instead of a screenshot of the current screen. In front, screenshots
// still work (a person may want to show a screen to their doctor).
class MainActivity : FlutterFragmentActivity() {

    // M22: reminders must ring on time, so the app asks for what the phone
    // needs INSIDE the app: battery exemption (a system dialog), the vendor's
    // autostart page (Xiaomi, Oppo, Vivo, Huawei, Samsung, ...), and the app's
    // own settings page as the last resort. Notifications and exact alarms
    // are handled in Dart through flutter_local_notifications.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The medicine alarm screen drawn by Flutter (DoseAlarmHost).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "medremind/alarm"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "shown" -> {
                    // The alarm screen replaces the cover; it shows no other
                    // data, so the window may stay over the lock screen.
                    removeCover()
                    result.success(true)
                }
                "close" -> {
                    closeAlarm()
                    result.success(true)
                }
                "unlock" -> unlockAndUncover { result.success(it) }
                else -> result.notImplemented()
            }
        }
        // Second exact alarm that opens the alarm screen over other apps.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "medremind/alarm_launch"
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "replace" -> {
                        val entries = (call.argument<List<Map<String, Any>>>("entries") ?: emptyList())
                            .map { entryOf(it, false) }
                        val keep = (call.argument<List<String>>("keepProfiles") ?: emptyList()).toSet()
                        AlarmLaunch.replace(applicationContext, entries, keep)
                        result.success(true)
                    }
                    "addTest" -> {
                        AlarmLaunch.addTest(applicationContext, entryOf(call.arguments as Map<String, Any>, true))
                        result.success(true)
                    }
                    "cancelDose" -> {
                        AlarmLaunch.cancelDose(applicationContext, call.argument<String>("doseId") ?: "")
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("alarm_launch", e.javaClass.simpleName, null)
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "medremind/reminder_permissions"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "manufacturer" -> result.success(Build.MANUFACTURER.lowercase())
                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }
                "requestIgnoreBatteryOptimizations" -> result.success(
                    tryStart(
                        Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                            .setData(Uri.parse("package:$packageName"))
                    ) || tryStart(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                )
                // Android 14+ can refuse full-screen alarms; older versions cannot.
                "canUseFullScreen" -> result.success(
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                        (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                            .canUseFullScreenIntent()
                )
                "openFullScreenSettings" -> result.success(
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
                        tryStart(
                            Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT)
                                .setData(Uri.parse("package:$packageName"))
                        )
                )
                // "Total silence" blocks alarms as well as notifications.
                "isTotalSilence" -> result.success(
                    (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                        .currentInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_NONE
                )
                "openSilenceSettings" -> result.success(
                    tryStart(Intent("android.settings.ZEN_MODE_SETTINGS"))
                )
                "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this))
                "openOverlaySettings" -> result.success(
                    tryStart(
                        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
                            .setData(Uri.parse("package:$packageName"))
                    )
                )
                // Xiaomi's own page "Other permissions" of this app: "Show on
                // Lock screen" and "Display pop-up windows while running in the
                // background". It is not a public API; false = it did not open.
                "openLockScreenPermissions" -> result.success(
                    tryStart(
                        Intent("miui.intent.action.APP_PERM_EDITOR")
                            .setClassName(
                                "com.miui.securitycenter",
                                "com.miui.permcenter.permissions.PermissionsEditorActivity"
                            )
                            .putExtra("extra_pkgname", packageName)
                    ) || tryStart(
                        Intent("miui.intent.action.APP_PERM_EDITOR")
                            .putExtra("extra_pkgname", packageName)
                    )
                )
                "openAutostartSettings" -> result.success(openAutostart())
                "openAppSettings" -> result.success(
                    tryStart(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                            .setData(Uri.parse("package:$packageName"))
                    )
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun entryOf(map: Map<String, Any>, test: Boolean) = AlarmLaunch.Entry(
        (map["id"] as Number).toInt(),
        (map["at"] as Number).toLong(),
        map["payload"] as String,
        test
    )

    private fun tryStart(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    // Vendor "autostart / background" pages. They are not a public API, so each
    // one is tried and the first that opens wins; false = none opened.
    private fun openAutostart(): Boolean {
        val pages = listOf(
            "com.miui.securitycenter" to "com.miui.permcenter.autostart.AutoStartManagementActivity",
            "com.coloros.safecenter" to "com.coloros.safecenter.permission.startup.StartupAppListActivity",
            "com.oppo.safe" to "com.oppo.safe.permission.startup.StartupAppListActivity",
            "com.vivo.permissionmanager" to "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
            "com.iqoo.secure" to "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity",
            "com.huawei.systemmanager" to "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity",
            "com.samsung.android.lool" to "com.samsung.android.sm.ui.battery.BatteryActivity",
            "com.asus.mobilemanager" to "com.asus.mobilemanager.autostart.AutoStartActivity",
            "com.transsion.phonemaster" to "com.cyin.himgr.autostart.AutoStartActivity"
        )
        for ((pkg, cls) in pages) {
            if (tryStart(Intent().setComponent(ComponentName(pkg, cls)))) return true
        }
        return false
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 13+: no screenshot in the recents list at all.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
        backWhenDone = intent?.getBooleanExtra("fromOverlay", false) == true
        coverIfAlarm(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Opened over another app by the alarm: when it is answered, go back to
        // that app. When this app was already in front there is nothing to go
        // back to.
        if (intent.getBooleanExtra("fromOverlay", false) &&
            !lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)
        ) {
            backWhenDone = true
        }
        coverIfAlarm(intent)
    }

    private var backWhenDone = false

    // A dose alarm may open the app over the lock screen. Nothing else of the
    // app may be readable there. Invariant: the window is allowed over the lock
    // screen only while this plain cover, or Flutter's alarm screen (which
    // replaces every app screen), is what it shows.
    private var alarmCover: View? = null
    private var uncoverWhenUnlocked = false

    private fun coverIfAlarm(intent: Intent?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1) return
        if (intent?.action != "SELECT_NOTIFICATION") return
        if (intent.getStringExtra("payload")?.contains("\"doseId\"") != true) return
        if (!isLocked()) return
        uncoverWhenUnlocked = false
        addCover()
        setShowWhenLocked(true)
        setTurnScreenOn(true)
        keepScreenOn()
    }

    // Without this the lock screen's short timeout turns the screen off while
    // the alarm is still ringing. Same length as the ringing (2 minutes).
    private val letScreenSleep = Runnable {
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    private fun keepScreenOn() {
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        window.decorView.removeCallbacks(letScreenSleep)
        window.decorView.postDelayed(letScreenSleep, 120_000L)
    }

    private fun isLocked() =
        (getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isKeyguardLocked

    private fun addCover() {
        if (alarmCover != null) return
        val pad = (32 * resources.displayMetrics.density).toInt()
        val title = TextView(this).apply {
            setText(R.string.alarm_cover_title)
            textSize = 28f
            setTextColor(Color.BLACK)
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, pad)
        }
        val open = Button(this).apply {
            setText(R.string.alarm_cover_open)
            textSize = 20f
            minHeight = (56 * resources.displayMetrics.density).toInt()
            setOnClickListener {
                silence(intent)
                unlockAndUncover {}
            }
        }
        val cover = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.WHITE)
            setPadding(pad, pad, pad, pad)
            // Touches must not reach the screen underneath.
            isClickable = true
            elevation = 100f
            addView(title)
            addView(open)
        }
        addContentView(
            cover,
            ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        )
        alarmCover = cover
    }

    private fun removeCover() {
        alarmCover?.let { (it.parent as? ViewGroup)?.removeView(it) }
        alarmCover = null
    }

    // All doses answered. On a locked phone the cover goes back on first, so
    // nothing of the app can flash while the window leaves the lock screen.
    private fun closeAlarm() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1 || !isLocked()) {
            uncover()
            if (backWhenDone) {
                backWhenDone = false
                moveTaskToBack(true)
            }
            return
        }
        addCover()
        letScreenSleep.run()
        uncoverWhenUnlocked = true
        setShowWhenLocked(false)
        setTurnScreenOn(false)
        moveTaskToBack(true)
    }

    // The person has seen the alarm: remove the ringing notification. If the
    // dose stays unanswered, the quiet follow-up still appears.
    private fun silence(alarm: Intent) {
        if (!alarm.hasExtra("notificationId")) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(alarm.getIntExtra("notificationId", 0))
    }

    private fun unlockAndUncover(done: (Boolean) -> Unit) {
        backWhenDone = false
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1 || !isLocked()) {
            uncover()
            done(true)
            return
        }
        val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        keyguard.requestDismissKeyguard(
            this,
            object : KeyguardManager.KeyguardDismissCallback() {
                override fun onDismissSucceeded() {
                    uncover()
                    done(true)
                }

                override fun onDismissCancelled() = done(false)

                override fun onDismissError() = done(false)
            }
        )
    }

    private fun uncover() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(false)
            setTurnScreenOn(false)
        }
        letScreenSleep.run()
        uncoverWhenUnlocked = false
        removeCover()
    }

    override fun onPause() {
        // Before the system takes the recents snapshot.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (uncoverWhenUnlocked && !isLocked()) uncover()
        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
