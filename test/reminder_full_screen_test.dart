import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/alarm_style.dart';
import 'package:med_remind_app/core/reminders/reminder_readiness.dart';
import 'package:med_remind_app/features/settings/reminder_readiness_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReminderReadiness _r(bool? fullScreen) => ReminderReadiness(
  notifications: true,
  exactAlarms: true,
  batteryUnrestricted: true,
  manufacturer: 'google',
  fullScreen: fullScreen,
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('refused full screen is missing; not relevant is not', () {
    expect(_r(false).missing, [ReminderStep.fullScreen]);
    expect(_r(false).atRisk, isTrue);
    expect(_r(false).blocked, isFalse);
    expect(_r(true).allGood, isTrue);
    expect(_r(null).allGood, isTrue);
  });

  testWidgets('the sheet offers it only when it matters', (tester) async {
    await tester.pumpWidget(
      _app(ReminderSetupSheet(check: () async => _r(false))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-allow-fullScreen')), findsOneWidget);

    await tester.pumpWidget(
      _app(ReminderSetupSheet(key: UniqueKey(), check: () async => _r(null))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-fullScreen')), findsNothing);
  });

  testWidgets('the card looks again when the alarm choice changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    bool? fullScreen = false;
    await tester.pumpWidget(
      _app(ReminderReadinessCard(service: () async => _r(fullScreen))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-readiness-card')), findsOneWidget);

    fullScreen = null;
    await AlarmStyle.setAlarm(false);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-readiness-card')), findsNothing);
  });
}
