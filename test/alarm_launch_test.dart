import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/alarm_launch.dart';
import 'package:med_remind_app/core/reminders/reminder_readiness.dart';
import 'package:med_remind_app/features/settings/reminder_readiness_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

ReminderReadiness _r(bool? overlay) => ReminderReadiness(
  notifications: true,
  exactAlarms: true,
  batteryUnrestricted: true,
  manufacturer: 'google',
  overlay: overlay,
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('AlarmLaunch', () {
    final calls = <(String, Object?)>[];
    setUp(() {
      calls.clear();
      AlarmLaunch.instance.invoke = (method, arguments) async {
        calls.add((method, arguments));
        return true;
      };
    });
    tearDown(() => AlarmLaunch.instance.invoke = null);

    test('replace sends the plan and the people to keep', () async {
      final at = DateTime.utc(2026, 12, 9, 10, 30);
      await AlarmLaunch.instance.replace(
        [LaunchEntry(id: 7, at: at, payload: '{"doseId":"d1"}')],
        keepProfiles: {'mum1'},
      );
      expect(calls.single.$1, 'replace');
      final args = calls.single.$2! as Map;
      expect(args['keepProfiles'], ['mum1']);
      expect((args['entries'] as List).single, {
        'id': 7,
        'at': at.millisecondsSinceEpoch,
        'payload': '{"doseId":"d1"}',
      });
    });

    test('an answered dose is cancelled by its id', () async {
      await AlarmLaunch.instance.cancelDose('d1');
      expect(calls.single.$1, 'cancelDose');
      expect(calls.single.$2, {'doseId': 'd1'});
    });

    test('a failing phone call never throws', () async {
      AlarmLaunch.instance.invoke = (method, arguments) async =>
          throw MissingPluginException();
      await AlarmLaunch.instance.cancelDose('d1');
    });
  });

  test('a refused overlay is listed; not relevant is not', () {
    expect(_r(false).missing, [ReminderStep.overlay]);
    expect(_r(false).allGood, isFalse);
    expect(_r(false).blocked, isFalse);
    expect(_r(true).allGood, isTrue);
    expect(_r(null).allGood, isTrue);
  });

  testWidgets('the sheet offers it only when it matters', (tester) async {
    final opened = <ReminderStep>[];
    await tester.pumpWidget(
      _app(
        ReminderSetupSheet(
          check: () async => _r(false),
          run: (step) async => opened.add(step),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reminder-allow-overlay')));
    await tester.pumpAndSettle();
    expect(opened, [ReminderStep.overlay]);

    await tester.pumpWidget(
      _app(ReminderSetupSheet(key: UniqueKey(), check: () async => _r(null))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-overlay')), findsNothing);
  });
}
