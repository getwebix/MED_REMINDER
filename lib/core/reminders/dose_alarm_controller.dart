import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the alarm screen needs. It travels in the notification payload, so the
/// screen works offline and before anything is read from the database.
class AlarmRequest {
  const AlarmRequest({
    required this.doseId,
    required this.profileId,
    required this.medName,
    required this.doseLabel,
    required this.at,
    required this.hide,
    this.person,
  });

  /// Whose dose it is; null when only one person's reminders ring here.
  final String? person;

  final String doseId;
  final String profileId;
  final String medName;
  final String doseLabel;
  final DateTime at;

  /// The lock screen setting when the alarm was set; unknown means hide.
  final bool hide;

  /// Null for anything that is not a dose reminder.
  static AlarmRequest? parse(String? payload) {
    if (payload == null) return null;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return AlarmRequest(
        doseId: map['doseId'] as String,
        profileId: map['profileId'] as String,
        medName: map['medName'] as String? ?? '',
        doseLabel: map['doseLabel'] as String? ?? '',
        at: DateTime.tryParse(map['at'] as String? ?? '') ?? DateTime.now(),
        hide: map['hide'] as bool? ?? true,
        person: map['person'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

/// The Android window of the alarm (MainActivity). It may be over the lock
/// screen; these calls take it away from there safely.
class AlarmWindow {
  const AlarmWindow();

  static const MethodChannel _channel = MethodChannel('medremind/alarm');

  /// The alarm screen is drawn: the native cover can go.
  Future<void> shown() => _call('shown');

  /// Everything is answered. A locked phone goes back to its lock screen.
  Future<void> close() => _call('close');

  /// Asks to unlock. False when the phone stays locked.
  Future<bool> unlock() async => await _call('unlock') ?? true;

  Future<bool?> _call(String method) async {
    try {
      return await _channel.invokeMethod<bool>(method);
    } on MissingPluginException {
      return null; // not Android
    }
  }
}

/// Which doses the full-screen alarm shows. Empty means no alarm screen.
class DoseAlarmController extends ChangeNotifier {
  DoseAlarmController({this.window = const AlarmWindow()});

  static final DoseAlarmController instance = DoseAlarmController();

  final AlarmWindow window;
  final Map<String, AlarmRequest> _requests = {};

  /// Records one answer ('taken', 'snooze' or 'skipped'); set by the scheduler.
  Future<void> Function(AlarmRequest request, String action)? record;

  /// Stops the ringing of these doses without answering them.
  Future<void> Function(Iterable<String> doseIds)? silence;

  bool get active => _requests.isNotEmpty;
  List<AlarmRequest> get requests => List.unmodifiable(_requests.values);

  void show(Iterable<AlarmRequest> requests) {
    var added = false;
    for (final request in requests) {
      added = !_requests.containsKey(request.doseId) || added;
      _requests.putIfAbsent(request.doseId, () => request);
    }
    if (added) notifyListeners();
  }

  Future<void> answer(String doseId, String action) async {
    final request = _requests[doseId];
    final save = record;
    if (request == null || save == null) {
      throw StateError('no alarm to answer');
    }
    await save(request, action);
  }

  /// Every dose is answered.
  Future<void> finish() async {
    await window.close();
    _clear();
  }

  /// Leaves the alarm for the app, which needs an unlocked phone.
  Future<void> openApp() async {
    if (!await window.unlock()) return;
    await silence?.call(_requests.keys.toList());
    _clear();
  }

  void _clear() {
    _requests.clear();
    notifyListeners();
  }
}
