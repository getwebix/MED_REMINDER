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
            "cancelDose" -> AlarmLaunch.cancelDose(app, args["doseId"] as? String ?: "")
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
