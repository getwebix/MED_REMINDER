import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/dose_alarm_planner.dart';
import 'package:med_remind_app/core/services/reminder_scheduler.dart';
import 'package:med_remind_app/models/dose.dart';

Dose dose(String id, DateTime at) => Dose(
  id: id,
  profileId: 'p',
  medicationId: 'm',
  medName: 'Med',
  doseLabel: '1 tab',
  scheduledAt: at,
  missDeadline: at.add(const Duration(minutes: 30)),
  createdAt: at,
);

void main() {
  final at = DateTime.utc(2026, 12, 11, 11, 58);

  test('a queued snooze rings at the snooze time', () {
    final until = at.add(const Duration(minutes: 10));
    final out = ReminderScheduler.withQueuedAnswers(
      [dose('a', at)],
      {'a': (action: 'snooze', snoozeUntil: until)},
    );
    expect(out.single.snoozedUntil, until);
    expect(out.single.missDeadline.isAfter(until), isTrue);
  });

  test('a queued Taken or Skip leaves the dose out', () {
    final out = ReminderScheduler.withQueuedAnswers(
      [dose('a', at), dose('b', at), dose('c', at)],
      {
        'a': (action: 'taken', snoozeUntil: null),
        'b': (action: 'skipped', snoozeUntil: null),
      },
    );
    expect(out.map((d) => d.id), ['c']);
  });

  test('nothing queued: the doses stay as they are', () {
    final d = dose('a', at);
    expect(ReminderScheduler.withQueuedAnswers([d], const {}), [d]);
  });

  test('only the earliest alarms are rung by the app', () {
    final plan = [
      for (var i = 3; i >= 0; i--)
        PlannedAlarm(
          dose: dose('d$i', at),
          index: 0,
          at: at.add(Duration(hours: i)),
        ),
    ];
    expect(
      ReminderScheduler.ownSoundUntil(plan, 2),
      at.add(const Duration(hours: 1)),
    );
    expect(
      ReminderScheduler.ownSoundUntil(plan, 9),
      at.add(const Duration(hours: 3)),
    );
    expect(ReminderScheduler.ownSoundUntil(const [], 9), isNull);
  });
}
