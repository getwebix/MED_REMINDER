import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/dose.dart';
import '../../repositories/dose_repository.dart';
import '../app_exception.dart';

/// ============================================================
/// REMINDER ACTION QUEUE — M8 step 3
/// ============================================================
///
/// Notification buttons (Taken / Skip / Snooze) are handled by a
/// background isolate that has no reliable auth or profile state, so
/// it only records the tap here. [replay] applies it on the next app
/// open or resume — exactly what the M8 spec asks for ("if the isolate
/// is killed before the write syncs, save the action locally and replay
/// it on the next app open").
class ReminderActionQueue {
  ReminderActionQueue._();

  static final ReminderActionQueue instance = ReminderActionQueue._();

  static const String _key = 'reminder_actions_v1';

  /// Snooze length used by the notification button.
  static const int snoozeMinutes = 10;

  /// Retry limit so a permanently failing action cannot wedge the queue.
  static const int _maxAttempts = 10;

  bool _replaying = false;

  /// How long a replayed write is waited for.
  @visibleForTesting
  Duration writeLimit = const Duration(seconds: 8);

  /// Test seams: who is signed in, and where a replayed action goes.
  @visibleForTesting
  String? Function()? uidProvider;
  @visibleForTesting
  DoseActionTarget? target;

  /// Records an action taken from a notification. Safe in a background isolate.
  Future<void> enqueue({
    required String doseId,
    required String profileId,
    required String action,
    int? snoozeMinutes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final actions = prefs.getStringList(_key) ?? <String>[];
    actions.add(
      jsonEncode({
        'doseId': doseId,
        'profileId': profileId,
        'action': action,
        'snoozeMinutes': ?snoozeMinutes,
        'attempts': 0,
        'queuedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
    await prefs.setStringList(_key, actions);
  }

  /// What is queued and not yet written, as dose id -> (action, when the
  /// snoozed alarm is due). Reminders are planned with these, so a snooze
  /// tapped on a slow line or in a closed app still rings.
  Future<Map<String, ({String action, DateTime? snoozeUntil})>>
  pending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final result = <String, ({String action, DateTime? snoozeUntil})>{};
    for (final raw in prefs.getStringList(_key) ?? const <String>[]) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final at = DateTime.tryParse(data['queuedAt'] as String? ?? '');
        final minutes = data['snoozeMinutes'] as int?;
        result[data['doseId'] as String] = (
          action: data['action'] as String,
          snoozeUntil: at != null && minutes != null
              ? at.add(Duration(minutes: minutes))
              : null,
        );
      } catch (_) {
        // A corrupt entry is dropped by replay().
      }
    }
    return result;
  }

  /// Applies every queued action. Safe to call repeatedly and concurrently.
  Future<void> replay() async {
    if (_replaying) return;
    _replaying = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      // Taps are written by another isolate; read what is on disk now.
      await prefs.reload();
      final queued = prefs.getStringList(_key) ?? <String>[];
      if (queued.isEmpty) return;

      final uid =
          (uidProvider ?? () => FirebaseAuth.instance.currentUser?.uid)();
      if (uid == null) {
        // Signed out: keep the queue, it replays after the next sign-in.
        return;
      }

      final remaining = <String>[];
      for (final raw in queued) {
        if (await _apply(raw, uid)) continue;

        final entry = jsonDecode(raw) as Map<String, dynamic>;
        final attempts = (entry['attempts'] as int? ?? 0) + 1;
        if (attempts >= _maxAttempts) {
          debugPrint(
            'ReminderActionQueue: dropping $raw after $_maxAttempts attempts',
          );
          continue;
        }
        entry['attempts'] = attempts;
        remaining.add(jsonEncode(entry));
      }

      // Keep anything tapped while this pass was running.
      await prefs.reload();
      final added = (prefs.getStringList(_key) ?? <String>[]).where(
        (raw) => !queued.contains(raw),
      );
      await prefs.setStringList(_key, [...remaining, ...added]);
      final applied = queued.length - remaining.length;
      if (applied > 0) {
        debugPrint(
          'ReminderActionQueue: applied $applied action(s), '
          '${remaining.length} pending',
        );
      }
    } finally {
      _replaying = false;
    }
  }

  /// Returns true when the entry should be removed from the queue.
  Future<bool> _apply(String raw, String uid) async {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return true; // corrupt entry — drop it
    }

    final doseId = data['doseId'] as String;
    final profileId = data['profileId'] as String;
    final action = data['action'] as String;
    final repository = target ?? DoseActionTarget.firestore();
    final tappedAt = DateTime.tryParse(data['queuedAt'] as String? ?? '');

    try {
      switch (action) {
        case 'taken':
          await repository
              .logDose(
                profileId: profileId,
                doseId: doseId,
                status: DoseStatus.taken,
                loggedBy: uid,
                loggedAt: tappedAt,
              )
              .timeout(writeLimit);
        case 'skipped':
          // No reason is recorded: the button does not ask for one.
          await repository
              .logDose(
                profileId: profileId,
                doseId: doseId,
                status: DoseStatus.skipped,
                loggedBy: uid,
                loggedAt: tappedAt,
              )
              .timeout(writeLimit);
        case 'snooze':
          await repository
              .snoozeDose(
                profileId: profileId,
                doseId: doseId,
                snoozeDuration: Duration(
                  minutes: data['snoozeMinutes'] as int? ?? snoozeMinutes,
                ),
              )
              .timeout(writeLimit);
        default:
          return true; // unknown action — drop it
      }
      debugPrint('ReminderActionQueue: $action applied to $doseId');
      return true;
    } on TimeoutException {
      // Offline: Firestore holds the write and sends it later. Applying it
      // again would only repeat it.
      return true;
    } on AppException catch (e) {
      // notFound: dose deleted. validation: malformed ids/fields — retrying
      // will never succeed.
      if (e.type == AppExceptionType.notFound ||
          e.type == AppExceptionType.validation) {
        return true;
      }
      debugPrint('ReminderActionQueue: $action failed on $doseId: $e');
      return false;
    } catch (e) {
      debugPrint('ReminderActionQueue: $action failed on $doseId: $e');
      return false;
    }
  }
}

/// What a replayed notification action does. The default talks to Firestore.
abstract class DoseActionTarget {
  factory DoseActionTarget.firestore() = _FirestoreDoseActionTarget;

  Future<void> logDose({
    required String profileId,
    required String doseId,
    required DoseStatus status,
    required String loggedBy,
    MissedDoseReason? reasonCode,
    DateTime? loggedAt,
  });

  Future<void> snoozeDose({
    required String profileId,
    required String doseId,
    required Duration snoozeDuration,
  });
}

class _FirestoreDoseActionTarget implements DoseActionTarget {
  _FirestoreDoseActionTarget();

  @override
  Future<void> logDose({
    required String profileId,
    required String doseId,
    required DoseStatus status,
    required String loggedBy,
    MissedDoseReason? reasonCode,
    DateTime? loggedAt,
  }) => DoseRepository.instance.logDose(
    profileId: profileId,
    doseId: doseId,
    status: status,
    loggedBy: loggedBy,
    reasonCode: reasonCode,
    loggedAt: loggedAt,
  );

  @override
  Future<void> snoozeDose({
    required String profileId,
    required String doseId,
    required Duration snoozeDuration,
  }) => DoseRepository.instance.snoozeDose(
    profileId: profileId,
    doseId: doseId,
    snoozeDuration: snoozeDuration,
  );
}
