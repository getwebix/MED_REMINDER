import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/alarm_style.dart';
import 'package:med_remind_app/core/services/reminder_scheduler.dart';
import 'package:med_remind_app/features/settings/alarm_style_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Source extends AlarmStyleSource {
  bool alarm = true;
  bool allowed = true;
  bool testFails = false;
  int tests = 0;

  @override
  Future<bool> isAlarm() async => alarm;
  @override
  Future<void> setAlarm(bool value) async => alarm = value;
  @override
  Future<bool> notificationsAllowed() async => allowed;
  @override
  Future<void> sendTest() async {
    if (testFails) throw StateError('secret');
    tests++;
  }
}

void main() {
  test('alarm is the default; the choice is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await AlarmStyle.isAlarm(), isTrue);
    await AlarmStyle.setAlarm(false);
    expect(await AlarmStyle.isAlarm(), isFalse);
  });

  test('notification only never goes full screen or repeats its sound', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final plain = ReminderScheduler.plainDetailsFor(true, l10n).android!;
    expect(plain.fullScreenIntent, isFalse);
    expect(plain.additionalFlags, isNull);
    expect(plain.timeoutAfter, isNull);
    expect(plain.audioAttributesUsage, AudioAttributesUsage.notification);
    expect(plain.actions!.map((a) => a.id), ['taken', 'skipped', 'snooze']);
    expect(plain.visibility, NotificationVisibility.private);
  });

  late _Source source;
  setUp(() => source = _Source());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: AlarmStyleCard(source: source)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('choosing saves at once; the test button sends one', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Notification only'));
    await tester.pumpAndSettle();
    expect(source.alarm, isFalse);
    await tester.tap(find.text('Send a test'));
    await tester.pumpAndSettle();
    expect(source.tests, 1);
    expect(find.textContaining('in 10 seconds'), findsOneWidget);
  });

  testWidgets('says so when nothing can ring, and when setting it fails', (
    tester,
  ) async {
    source.allowed = false;
    await pump(tester);
    await tester.tap(find.text('Send a test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect(source.tests, 0);

    source
      ..allowed = true
      ..testFails = true;
    await tester.tap(find.text('Send a test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be set'), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);
  });
}
