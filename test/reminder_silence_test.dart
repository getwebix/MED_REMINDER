import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/reminder_readiness.dart';
import 'package:med_remind_app/features/settings/reminder_readiness_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

ReminderReadiness _r({required bool silence}) => ReminderReadiness(
  notifications: true,
  exactAlarms: true,
  batteryUnrestricted: true,
  manufacturer: 'google',
  totalSilence: silence,
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test(
    'total silence stops reminders and is listed first after notifications',
    () {
      final r = _r(silence: true);
      expect(r.missing, [ReminderStep.silence]);
      expect(r.blocked, isTrue);
      expect(r.allGood, isFalse);
      expect(_r(silence: false).allGood, isTrue);
    },
  );

  testWidgets('the sheet explains it and opens the phone settings', (
    tester,
  ) async {
    final opened = <ReminderStep>[];
    await tester.pumpWidget(
      _app(
        ReminderSetupSheet(
          check: () async => _r(silence: true),
          run: (step) async => opened.add(step),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-silence')), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminder-allow-silence')));
    await tester.pumpAndSettle();
    expect(opened, [ReminderStep.silence]);
  });

  testWidgets('no row when the phone is not on total silence', (tester) async {
    await tester.pumpWidget(
      _app(ReminderSetupSheet(check: () async => _r(silence: false))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-silence')), findsNothing);
  });
}
