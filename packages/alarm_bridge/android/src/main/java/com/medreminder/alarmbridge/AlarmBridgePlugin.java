package com.medreminder.alarmbridge;

import android.content.Context;
import android.util.Log;

import androidx.annotation.NonNull;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;

import java.lang.reflect.Method;

/**
 * Registers "medremind/alarm_launch" in every engine, so that alarms are kept
 * in step also when reminders are rescheduled from a notification button
 * (that runs in a background engine without MainActivity). The work itself is
 * done by the app's AlarmLaunchBridge, found by name: the app depends on this
 * plugin, not the other way round.
 */
public class AlarmBridgePlugin implements FlutterPlugin {
  private static final String TAG = "AlarmBridge";
  private MethodChannel channel;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    final Context context = binding.getApplicationContext();
    channel = new MethodChannel(binding.getBinaryMessenger(), "medremind/alarm_launch");
    channel.setMethodCallHandler((call, result) -> {
      try {
        Class<?> bridge = Class.forName(context.getPackageName() + ".AlarmLaunchBridge");
        Method handle = bridge.getMethod("handle", Context.class, String.class, Object.class);
        Object handled = handle.invoke(null, context, call.method, call.arguments);
        if (Boolean.FALSE.equals(handled)) {
          result.notImplemented();
        } else {
          result.success(true);
        }
      } catch (Exception e) {
        Log.w(TAG, call.method + " failed: " + e);
        result.error("alarm_launch", e.getClass().getSimpleName(), null);
      }
    });
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    if (channel != null) channel.setMethodCallHandler(null);
    channel = null;
  }
}
