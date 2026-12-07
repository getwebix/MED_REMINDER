import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/coalesced_run.dart';
import 'package:med_remind_app/core/services/reminder_action_queue.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Target implements DoseActionTarget {
  Future<void> Function(String dose) onLog = (_) async {};

  @override
  Future<void> logDose({
    required String profileId,
    required String doseId,
    required DoseStatus status,
    required String loggedBy,
    MissedDoseReason? reasonCode,
    DateTime? loggedAt,
  }) => onLog(doseId);

  @override
  Future<void> snoozeDose({
    required String profileId,
    required String doseId,
    required Duration snoozeDuration,
  }) async {}
}

void main() {
  test('a request during a run makes one more run', () async {
    final gate = Completer<void>();
    var runs = 0;
    final run = CoalescedRun(() async {
      runs++;
      if (runs == 1) await gate.future;
    });
    final first = run();
    final second = run();
    final third = run();
    gate.complete();
    await Future.wait([first, second, third]);
    expect(runs, 2);
    await run();
    expect(runs, 3);
  });

  test('a failing run does not block the next one', () async {
    var runs = 0;
    final run = CoalescedRun(() async {
      runs++;
      throw Exception('offline');
    });
    await run();
    await run();
    expect(runs, 2);
  });

  group('queued notification taps', () {
    final queue = ReminderActionQueue.instance;
    late Target target;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      target = Target();
      queue.target = target;
      queue.uidProvider = () => 'u1';
      queue.writeLimit = const Duration(milliseconds: 30);
    });

    Future<void> tap(String dose) =>
        queue.enqueue(doseId: dose, profileId: 'p1', action: 'taken');

    Future<List<String>> stored() async =>
        (await SharedPreferences.getInstance()).getStringList(
          'reminder_actions_v1',
        ) ??
        [];

    test('offline, a write with no answer does not hang the app', () async {
      target.onLog = (_) => Completer<void>().future;
      await tap('d1');
      await queue.replay();
      expect(await stored(), isEmpty);
    });

    test('a tap made during a replay is not lost', () async {
      target.onLog = (dose) async {
        if (dose == 'd1') await tap('d2');
      };
      await tap('d1');
      await queue.replay();
      expect((await stored()).single, contains('d2'));
    });
  });
}
