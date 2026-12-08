import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How dose reminders ring on this phone. Kept on the phone, not in the
/// account: one person may want an alarm on one device only.
class AlarmStyle {
  const AlarmStyle._();

  /// Counts the changes, so that open screens can look again.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static const String _key = 'dose_alarm_style_notification_only';

  /// True: a full-screen alarm (the default). Also true when unreadable, so a
  /// dose is never quieter than the person expects.
  static Future<bool> isAlarm() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return !(prefs.getBool(_key) ?? false);
    } catch (_) {
      return true;
    }
  }

  static Future<void> setAlarm(bool alarm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, !alarm);
    changes.value++;
  }
}
