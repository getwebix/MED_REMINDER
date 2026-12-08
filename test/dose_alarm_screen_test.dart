import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:med_remind_app/features/home/dose_alarm_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

void main() {
  setUpAll(initializeDateFormatting);

  AlarmDose dose(String id, String name) => AlarmDose(
    id: id,
    medName: name,
    doseLabel: '1 tablet $id',
    time: DateTime(2026, 1, 1, 8),
  );

  late List<String> answers;
  late int done;

  setUp(() {
    answers = [];
    done = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool hide = false,
    List<AlarmDose>? doses,
    Future<void> Function()? save,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: DoseAlarmScreen(
        doses: doses ?? [dose('a', 'Aspirin')],
        hideNames: hide,
        snoozeMinutes: 10,
        onAnswer: (d, answer) async {
          await save?.call();
          answers.add('${d.id}:${answer.name}');
        },
        onDone: () => done++,
      ),
    ),
  );

  testWidgets('shows the medicine, the dose, the time and three buttons', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text('1 tablet a'), findsOneWidget);
    expect(find.textContaining('8:00'), findsOneWidget);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('Snooze 10 min'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Open the app'), findsNothing);
  });

  testWidgets('hidden names show neither the medicine nor the dose', (
    tester,
  ) async {
    await pump(tester, hide: true);
    expect(find.textContaining('Aspirin'), findsNothing);
    expect(find.textContaining('tablet'), findsNothing);
    expect(find.text('Medicine 1'), findsOneWidget);
  });

  testWidgets('each medicine is answered on its own; done after the last', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, hide: true, doses: [dose('a', 'One'), dose('b', 'Two')]);
    await tester.tap(find.text('Taken').first);
    await tester.pumpAndSettle();
    expect(done, 0);
    // The second keeps its number.
    expect(find.text('Medicine 2'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(answers, ['a:taken', 'b:skipped']);
    expect(done, 1);
  });

  testWidgets('a second tap while saving records nothing more', (tester) async {
    final gate = Completer<void>();
    await pump(tester, save: () => gate.future);
    await tester.tap(find.text('Snooze 10 min'));
    await tester.pump();
    await tester.tap(find.text('Taken'));
    gate.complete();
    await tester.pumpAndSettle();
    expect(answers, ['a:snooze']);
  });

  testWidgets('a failed save keeps the dose and says so', (tester) async {
    await pump(tester, save: () async => throw StateError('secret detail'));
    await tester.tap(find.text('Taken'));
    await tester.pumpAndSettle();
    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text('Could not save. Please try again.'), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);
    expect(done, 0);
  });

  testWidgets('fits a small phone with large text in every language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(
        tester,
        locale: locale,
        textScale: 2,
        doses: [dose('a', 'A very long medicine name 500 mg extended')],
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
}
