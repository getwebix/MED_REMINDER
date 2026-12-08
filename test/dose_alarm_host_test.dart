import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:med_remind_app/core/reminders/dose_alarm_controller.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/dose_alarm_host.dart';

class _Window extends AlarmWindow {
  final List<String> calls = [];
  bool unlocks = true;

  @override
  Future<void> shown() async => calls.add('shown');
  @override
  Future<void> close() async => calls.add('close');
  @override
  Future<bool> unlock() async {
    calls.add('unlock');
    return unlocks;
  }
}

String _payload(String id, {bool hide = false}) => jsonEncode({
  'doseId': id,
  'profileId': 'p',
  'medName': 'Med $id',
  'doseLabel': '1 tablet',
  'at': '2026-01-01T08:00:00Z',
  'hide': hide,
});

void main() {
  setUpAll(initializeDateFormatting);

  late _Window window;
  late DoseAlarmController alarm;
  late List<String> recorded;
  late List<String> silenced;

  setUp(() {
    window = _Window();
    recorded = [];
    silenced = [];
    alarm = DoseAlarmController(window: window)
      ..record = (r, action) async {
        recorded.add('${r.profileId}/${r.doseId}:$action');
      }
      ..silence = (ids) async => silenced.addAll(ids);
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            DoseAlarmHost(controller: alarm, child: child!),
        home: const Scaffold(body: Text('private health data')),
      ),
    );
  }

  Future<void> ring(WidgetTester tester, List<String> payloads) async {
    alarm.show(payloads.map((p) => AlarmRequest.parse(p)!));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  test('only dose reminders are alarms; unknown privacy means hidden', () {
    expect(AlarmRequest.parse(null), isNull);
    expect(AlarmRequest.parse('{"type":"appointment"}'), isNull);
    expect(AlarmRequest.parse('{"doseId":"d","profileId":"p"}')!.hide, isTrue);
  });

  testWidgets('the alarm replaces the app, which cannot be seen or read', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(find.text('private health data'), findsOneWidget);
    await ring(tester, [_payload('a')]);
    expect(find.text('private health data'), findsNothing);
    expect(find.bySemanticsLabel('private health data'), findsNothing);
    expect(find.text('Med a'), findsOneWidget);
    expect(window.calls, ['shown']);
    semantics.dispose();
  });

  testWidgets('a second alarm joins; the app returns after the last answer', (
    tester,
  ) async {
    await pump(tester);
    await ring(tester, [_payload('a')]);
    await ring(tester, [_payload('a'), _payload('b')]);
    expect(find.text('Med a'), findsOneWidget);
    expect(find.text('Med b'), findsOneWidget);

    await tester.tap(find.text('Taken').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snooze 10 min'));
    await tester.pumpAndSettle();

    expect(recorded, ['p/a:taken', 'p/b:snooze']);
    expect(window.calls, ['shown', 'close']);
    expect(find.text('private health data'), findsOneWidget);
  });

  testWidgets('one hidden reminder hides every name', (tester) async {
    await pump(tester);
    await ring(tester, [_payload('a'), _payload('b', hide: true)]);
    expect(find.textContaining('Med a'), findsNothing);
    expect(find.text('Medicine 1'), findsOneWidget);
  });

  testWidgets('opening the app needs the unlock to succeed', (tester) async {
    await pump(tester);
    await ring(tester, [_payload('a')]);
    window.unlocks = false;
    await tester.tap(find.text('Open the app'));
    await tester.pumpAndSettle();
    expect(find.text('private health data'), findsNothing);
    expect(silenced, isEmpty);

    window.unlocks = true;
    await tester.tap(find.text('Open the app'));
    await tester.pumpAndSettle();
    expect(find.text('private health data'), findsOneWidget);
    expect(silenced, ['a']);
    expect(recorded, isEmpty);
  });
}
