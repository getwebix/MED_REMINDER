import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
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
