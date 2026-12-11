package com.medreminder.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log

// Plays the medicine alarm itself, on the phone's alarm volume, like a clock
// app. A notification's own sound is muted by some phones (Xiaomi and others)
// in silent mode; the alarm stream is not. The dose notification stays silent
// and carries the buttons; this sound stops as soon as that notification is
// gone (answered, snoozed, swiped away, or timed out) or after RING_MS.
class AlarmSoundService : Service() {
    companion object {
        private const val CHANNEL = "dose_alarm_sound"
        private const val ONGOING_ID = 0x5A1A
        private const val EXTRA_ID = "notificationId"
        private const val ACTION_STOP = "com.medreminder.app.ALARM_SOUND_STOP"
        private const val RING_MS = 2 * 60 * 1000L
        private const val CHECK_MS = 1000L

        // The dose notification is posted by the notification plugin at the
        // same minute, a moment before or after; it may take this long.
        private const val APPEAR_MS = 15 * 1000L

        private const val PREFS = "FlutterSharedPreferences"
        private const val TAG = "AlarmSound"

        // Notifications whose sound was stopped with "Stop sound": opening
        // the alarm screen for them does not start it again.
        private val silenced = mutableSetOf<Int>()

        fun start(context: Context, notificationId: Int): Boolean = if (notificationId in silenced) {
            false
        } else try {
            val intent = Intent(context, AlarmSoundService::class.java)
                .putExtra(EXTRA_ID, notificationId)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            true
        } catch (e: Exception) {
            // Not allowed to start from the background right now: the
            // notification is still shown.
            Log.w(TAG, "service not started: ${e.javaClass.simpleName}")
            false
        }

        fun stop(context: Context) {
            try {
                context.stopService(Intent(context, AlarmSoundService::class.java))
            } catch (e: Exception) {
            }
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val ringing = mutableMapOf<Int, Long>()
    private val seen = mutableSetOf<Int>()
    private var player: MediaPlayer? = null
    private var ringtone: Ringtone? = null
    private var focus: AudioFocusRequest? = null
    private var vibrator: Vibrator? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground()
        // "Stop" on the ringing line: silence only, the dose reminder stays.
        if (intent?.action == ACTION_STOP) {
            silenced.addAll(ringing.keys)
            ringing.clear()
            stopSelf()
            return START_NOT_STICKY
        }
        val id = intent?.getIntExtra(EXTRA_ID, 0) ?: 0
        if (id == 0) {
            stopSelf()
            return START_NOT_STICKY
        }
        ringing[id] = System.currentTimeMillis()
        if (player == null) play()
        handler.removeCallbacks(check)
        handler.postDelayed(check, CHECK_MS)
        return START_NOT_STICKY
    }

    private fun text(key: String, fallback: String): String =
        getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString("flutter.$key", null) ?: fallback

    private fun goForeground() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL,
                    text("alarm_sound_channel", "Alarm sound"),
                    NotificationManager.IMPORTANCE_LOW
                ).apply {
                    setSound(null, null)
                    enableVibration(false)
                    setShowBadge(false)
                }
            )
        }
        val open = PendingIntent.getActivity(
            this,
            ONGOING_ID,
            packageManager.getLaunchIntentForPackage(packageName) ?: Intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stop = PendingIntent.getService(
            this,
            ONGOING_ID + 1,
            Intent(this, AlarmSoundService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(resources.getIdentifier("ic_stat_medication", "drawable", packageName)
                .takeIf { it != 0 } ?: applicationInfo.icon)
            .setContentTitle(text("alarm_sound_text", "Medicine alarm ringing"))
            .setContentIntent(open)
            .addAction(
                Notification.Action.Builder(null, text("alarm_sound_stop", "Stop sound"), stop).build()
            )
            .setOngoing(true)
            .setCategory(Notification.CATEGORY_ALARM)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                ONGOING_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
            )
        } else {
            startForeground(ONGOING_ID, notification)
        }
    }

    private fun play() {
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .build()
                .also { audio.requestAudioFocus(it) }
        }
        // The chosen alarm tone, then the system defaults. A tone the app may
        // not read (some phones keep it in a private folder) must not leave
        // the alarm silent.
        val tones = listOfNotNull(
            RingtoneManager.getActualDefaultRingtoneUri(this, RingtoneManager.TYPE_ALARM),
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE),
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        ).distinct()
        for (tone in tones) {
            player = try {
                MediaPlayer().apply {
                    setAudioAttributes(attributes)
                    setDataSource(this@AlarmSoundService, tone)
                    isLooping = true
                    prepare()
                    start()
                }
            } catch (e: Exception) {
                Log.w(TAG, "tone $tone not played: ${e.javaClass.simpleName} ${e.message}")
                null
            }
            if (player != null) {
                Log.i(TAG, "playing $tone")
                break
            }
        }
        if (player == null) {
            ringtone = try {
                RingtoneManager.getRingtone(this, tones.firstOrNull())?.apply {
                    audioAttributes = attributes
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) isLooping = true
                    play()
                }
            } catch (e: Exception) {
                Log.w(TAG, "ringtone not played: ${e.javaClass.simpleName}")
                null
            }
        }
        vibrate()
    }

    private fun vibrate() {
        val v = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager).defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
        vibrator = v
        val pattern = longArrayOf(0, 800, 800)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                v.vibrate(
                    VibrationEffect.createWaveform(pattern, 0),
                    AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
                )
            } else {
                @Suppress("DEPRECATION")
                v.vibrate(pattern, 0)
            }
        } catch (e: Exception) {
        }
    }

    // Keeps ringing while at least one of its dose notifications is on screen.
    private val check = object : Runnable {
        override fun run() {
            val now = System.currentTimeMillis()
            val shown = try {
                (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                    .activeNotifications.map { it.id }.toSet()
            } catch (e: Exception) {
                emptySet()
            }
            val iterator = ringing.entries.iterator()
            while (iterator.hasNext()) {
                val (id, since) = iterator.next()
                if (id in shown) seen.add(id)
                val gone = id !in shown && (id in seen || now - since > APPEAR_MS)
                if (gone || now - since > RING_MS) {
                    iterator.remove()
                    seen.remove(id)
                }
            }
            if (ringing.isEmpty()) {
                stopSelf()
            } else {
                handler.postDelayed(this, CHECK_MS)
            }
        }
    }

    override fun onDestroy() {
        handler.removeCallbacks(check)
        try {
            player?.stop()
        } catch (e: Exception) {
        }
        player?.release()
        player = null
        try {
            ringtone?.stop()
        } catch (e: Exception) {
        }
        ringtone = null
        vibrator?.cancel()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let {
                (getSystemService(Context.AUDIO_SERVICE) as AudioManager).abandonAudioFocusRequest(it)
            }
        }
        super.onDestroy()
    }
}
