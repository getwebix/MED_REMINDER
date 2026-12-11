import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One alarm that opens the alarm screen by itself: the notification id, when,
/// and the same payload the notification carries.
class LaunchEntry {
  const LaunchEntry({
    required this.id,
    required this.at,
    required this.payload,
  });

  final int id;
  final DateTime at;
  final String payload;

  Map<String, Object> toMap() => {
    'id': id,
    'at': at.millisecondsSinceEpoch,
    'payload': payload,
  };
}

/// Android only. A second exact alarm for each dose lets the alarm screen open
/// over the app in use, when the person allowed "Display over other apps".
/// Every call is safe to fail: the notification alarm is always there.
class AlarmLaunch {
  AlarmLaunch._();

  static final AlarmLaunch instance = AlarmLaunch._();

  static const MethodChannel _channel = MethodChannel('medremind/alarm_launch');

  /// Test seam: where calls go.
  @visibleForTesting
  Future<Object?> Function(String method, Object? arguments)? invoke;

  Future<void> _call(String method, Object? arguments) async {
    if (invoke == null && !Platform.isAndroid) return;
    try {
      await (invoke ?? _channel.invokeMethod)(method, arguments);
    } on MissingPluginException {
      // Not Android, or a build without the alarm_bridge plugin.
      debugPrint('AlarmLaunch: $method not connected');
    } on PlatformException catch (e) {
      debugPrint('AlarmLaunch: $method failed (${e.code})');
    }
  }

  /// The whole plan. [keepProfiles] are people whose doses could not be read
  /// this time: their earlier entries stay.
  Future<void> replace(
    Iterable<LaunchEntry> entries, {
    Set<String> keepProfiles = const {},
  }) => _call('replace', {
    'entries': [for (final e in entries) e.toMap()],
    'keepProfiles': keepProfiles.toList(),
  });

  /// One alarm more (a snooze), the others stay.
  Future<void> add(LaunchEntry entry) => _call('add', entry.toMap());

  /// The "send a test" reminder.
  Future<void> addTest(LaunchEntry entry) => _call('addTest', entry.toMap());

  /// The alarm screen is up for these notifications: the app's own alarm
  /// sound starts now (it may have been held back by the phone).
  Future<void> ring(Iterable<int> notificationIds) =>
      _call('ring', {'ids': notificationIds.toList()});

  /// A dose that was answered must not open the screen later.
  Future<void> cancelDose(String doseId) =>
      _call('cancelDose', {'doseId': doseId});
}
