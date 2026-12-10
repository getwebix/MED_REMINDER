# ML Kit Text Recognition — missing classes fix
# (Chinese/Japanese/Korean/Devanagari hum use nahi karte)
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
# Found by name from the alarm_bridge plugin (packages/alarm_bridge).
-keep class com.medreminder.app.AlarmLaunchBridge { public static *; }
