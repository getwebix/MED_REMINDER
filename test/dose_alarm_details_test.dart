import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/dose_alarm_planner.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:med_remind_app/core/services/reminder_scheduler.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocalizations.supportedLocales.first);

  test('a dose reminder asks to ring as a full-screen alarm', () {
    final android = ReminderScheduler.detailsFor(true, l10n).android!;
    expect(android.channelId, 'dose_alarms');
    expect(android.fullScreenIntent, isTrue);
    expect(android.category, AndroidNotificationCategory.alarm);
    expect(android.audioAttributesUsage, AudioAttributesUsage.alarm);
    expect(android.sound, isA<UriAndroidNotificationSound>());
    expect(android.actions!.map((a) => a.id), ['taken', 'skipped', 'snooze']);
  });

  test('when the app rings itself the notification is silent', () {
    final android = ReminderScheduler.detailsFor(
      true,
      l10n,
      ownSound: true,
    ).android!;
    expect(android.channelId, ReminderScheduler.silentChannelId);
    expect(android.playSound, isFalse);
    expect(android.sound, isNull);
    expect(android.enableVibration, isFalse);
    expect(android.additionalFlags, isNull);
    // Still the full-screen alarm with the same buttons and the same end.
    expect(android.fullScreenIntent, isTrue);
    expect(android.category, AndroidNotificationCategory.alarm);
    expect(android.timeoutAfter, 120000);
    expect(android.actions!.map((a) => a.id), ['taken', 'skipped', 'snooze']);
  });

  test('the alarm repeats its sound and stops by itself', () {
    final android = ReminderScheduler.detailsFor(true, l10n).android!;
    expect(android.additionalFlags, [4]);
    expect(android.timeoutAfter, 120000);
  });

  test('what stays afterwards is silent and keeps the buttons', () {
    final quiet = ReminderScheduler.quietDetailsFor(true, l10n).android!;
    expect(quiet.playSound, isFalse);
    expect(quiet.fullScreenIntent, isFalse);
    expect(quiet.additionalFlags, isNull);
    expect(quiet.timeoutAfter, isNull);
    expect(quiet.actions!.map((a) => a.id), ['taken', 'skipped', 'snooze']);
    expect(quiet.visibility, NotificationVisibility.private);
  });

  test('a follow-up is kept only while its alarm is unanswered', () {
    final now = DateTime.utc(2026, 1, 1, 9);
    String payload(DateTime rang) =>
        '{"doseId":"d","quietAfter":"${rang.toIso8601String()}"}';
    final rang = payload(now.subtract(const Duration(minutes: 1)));
    final later = payload(now.add(const Duration(minutes: 1)));
    expect(ReminderScheduler.keepsQuiet(rang, now, {'d'}), isTrue);
    expect(ReminderScheduler.keepsQuiet(rang, now, {}), isFalse);
    expect(ReminderScheduler.keepsQuiet(later, now, {'d'}), isFalse);
    expect(ReminderScheduler.keepsQuiet('{"doseId":"d"}', now, {'d'}), isFalse);
    expect(ReminderScheduler.keepsQuiet(null, now, {'d'}), isFalse);
  });

  test('answered and snoozed doses are silenced, missed ones are not', () {
    final now = DateTime(2026, 1, 1, 9);
    Dose dose(String id, DoseStatus status, {DateTime? snoozedUntil}) => Dose(
      id: id,
      profileId: 'p',
      medicationId: 'm',
      medName: 'x',
      doseLabel: '1',
      scheduledAt: now,
      missDeadline: now,
      createdAt: now,
      status: status,
      snoozedUntil: snoozedUntil,
    );
    expect(
      DoseAlarmPlanner.toSilence([
        dose('taken', DoseStatus.taken),
        dose('skipped', DoseStatus.skipped),
        dose('missed', DoseStatus.missed),
        dose('open', DoseStatus.pending),
        dose(
          'later',
          DoseStatus.pending,
          snoozedUntil: now.add(const Duration(minutes: 10)),
        ),
        dose(
          'ringing',
          DoseStatus.pending,
          snoozedUntil: now.subtract(const Duration(minutes: 1)),
        ),
      ], now),
      ['taken', 'skipped', 'later'],
    );
  });

  test('a button pressed while the app is open is announced to it', () async {
    var heard = 0;
    ReminderScheduler.instance.listenForActions(() => heard++);
    ReminderScheduler.announceAction();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(heard, 1);
  });

  test('the lock screen choice still decides what the notification shows', () {
    expect(
      ReminderScheduler.detailsFor(true, l10n).android!.visibility,
      NotificationVisibility.private,
    );
    expect(
      ReminderScheduler.detailsFor(false, l10n).android!.visibility,
      NotificationVisibility.public,
    );
  });

  test('Android has the full-screen permission and the cover texts', () {
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('android.permission.USE_FULL_SCREEN_INTENT'),
    );
    for (final folder in [
      'values',
      'values-es',
      'values-fr',
      'values-ar',
      'values-hi',
    ]) {
      final xml = File('android/app/src/main/res/$folder/strings.xml')
          .readAsStringSync();
      expect(xml, contains('alarm_cover_title'), reason: folder);
      expect(xml, contains('alarm_cover_open'), reason: folder);
    }
  });
}
