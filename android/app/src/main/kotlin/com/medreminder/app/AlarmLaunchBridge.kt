package com.medreminder.app

import android.content.Context

// Called by the alarm_bridge plugin (packages/alarm_bridge) from any Flutter
// engine, the background one included. False = unknown method.
object AlarmLaunchBridge {
    @JvmStatic
    @Suppress("UNCHECKED_CAST")
    fun handle(context: Context, method: String, arguments: Any?): Boolean {
        val app = context.applicationContext
        val args = arguments as? Map<String, Any?> ?: emptyMap()
        when (method) {
            "replace" -> {
                val entries = (args["entries"] as? List<Map<String, Any>> ?: emptyList())
                    .map { entryOf(it, false) }
                val keep = (args["keepProfiles"] as? List<String> ?: emptyList()).toSet()
                AlarmLaunch.replace(app, entries, keep)
            }
            "addTest" -> AlarmLaunch.addTest(app, entryOf(args as Map<String, Any>, true))
            "add" -> AlarmLaunch.add(app, entryOf(args as Map<String, Any>, false))
            "cancelDose" -> AlarmLaunch.cancelDose(app, args["doseId"] as? String ?: "")
            // The alarm screen is up: ring now, even if the alarm above was
            // held back by the phone. Only where the app plays the sound.
            "ring" -> {
                val on = app.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                    .getBoolean("flutter.alarm_own_sound", false)
                if (on) {
                    for (id in args["ids"] as? List<Number> ?: emptyList()) {
                        AlarmSoundService.start(app, id.toInt())
                    }
                }
            }
            else -> return false
        }
        return true
    }

    private fun entryOf(map: Map<String, Any>, test: Boolean) = AlarmLaunch.Entry(
        (map["id"] as Number).toInt(),
        (map["at"] as Number).toLong(),
        map["payload"] as String,
        test
    )
}
