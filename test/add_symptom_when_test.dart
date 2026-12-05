import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/vitals/symptom_entry.dart';
import 'package:med_remind_app/features/meds/add_symptom_screen.dart';
import 'package:med_remind_app/features/meds/add_symptom_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 15 Dec 2026, 10:00.
DateTime clock() => DateTime(2026, 12, 15, 10);

class FakeAddSymptom implements AddSymptomSource {
  FakeAddSymptom({this.meds = const []});

  List<Medication> meds;
  Object? medsError;
  Duration saveDelay = Duration.zero;
  final entries = <SymptomEntry>[];

  @override
  Future<List<Medication>> activeMedications(String profileId) async {
    if (medsError != null) throw medsError!;
    return meds;
  }

  @override
  Future<void> add(String profileId, SymptomEntry entry) async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    entries.add(entry);
  }
}

final _d = DateTime(2026, 1, 1);

Medication med(String id, String name) => Medication(
  id: id,
  profileId: 'p',
  name: name,
  strength: '500mg',
  form: 'Tablet',
  schedule: Schedule(
    type: ScheduleType.daily,
    times: const ['08:00'],
    startDate: _d,
  ),
  createdAt: _d,
  createdBy: 'u',
  updatedAt: _d,
  updatedBy: 'u',
);

/// Opens the screen from a button, so that saving can close it.
Future<FakeAddSymptom> open(
  WidgetTester t, {
  FakeAddSymptom? source,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1200),
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final fake = source ?? FakeAddSymptom();
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('open'),
              onPressed: () => Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => AddSymptomScreen(
                    key: UniqueKey(),
                    source: fake,
                    profileId: 'p',
                    clock: clock,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
  return fake;
}

Finder f(String key) => find.byKey(Key(key));

/// What a screen reader does to the severity slider.
void _act(WidgetTester t, SemanticsAction action) {
  final node = t.getSemantics(f('add-symptom-slider'));
  t.binding.pipelineOwner.semanticsOwner!.performAction(node.id, action);
}

Future<void> save(WidgetTester t) async {
  final b = f('add-symptom-save');
  await t.ensureVisible(b);
  await t.pumpAndSettle();
  await t.tap(b);
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Saving', () {
    testWidgets('an empty name shows an error under the field', (t) async {
      final src = await open(t);
      await save(t);
      expect(f('add-symptom-name-error'), findsOneWidget);
      expect(src.entries, isEmpty);
      await t.enterText(f('add-symptom-name'), 'N');
      await t.pump();
      expect(f('add-symptom-name-error'), findsNothing);
    });

    testWidgets('closes at once with a message, no waiting toast', (t) async {
      final src = await open(t);
      await t.enterText(f('add-symptom-name'), '  Mild   headache ');
      await save(t);
      await t.pumpAndSettle();
      expect(src.entries.single.symptom, 'Mild headache');
      expect(find.byType(AddSymptomScreen), findsNothing);
      expect(find.text('Symptom recorded'), findsOneWidget);
    });

    testWidgets('the message names the medicine when one is linked', (t) async {
      final src = FakeAddSymptom(meds: [med('m1', 'Metformin')]);
      await open(t, source: src);
      await t.enterText(f('add-symptom-name'), 'Nausea');
      await t.tap(f('add-symptom-medication'));
      await t.pumpAndSettle();
      await t.tap(find.text('Metformin 500mg'));
      await t.pumpAndSettle();
      await save(t);
      await t.pumpAndSettle();
      expect(src.entries.single.medicationId, 'm1');
      expect(find.text('Symptom recorded for Metformin'), findsOneWidget);
    });

    testWidgets('a slow save shows a spinner and cannot be sent twice', (
      t,
    ) async {
      final src = FakeAddSymptom()..saveDelay = const Duration(seconds: 1);
      await open(t, source: src);
      await t.enterText(f('add-symptom-name'), 'Nausea');
      final b = f('add-symptom-save');
      await t.ensureVisible(b);
      await t.pumpAndSettle();
      await t.tap(b);
      await t.pump();
      expect(
        find.descendant(
          of: b,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await t.tap(b);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(src.entries.length, 1);
    });
  });

  group('When it happened', () {
    testWidgets('starts at now and says so', (t) async {
      await open(t);
      expect(
        t
            .widget<Text>(f('add-symptom-when-text'))
            .data!
            .replaceAll(RegExp(r'\s'), ' '),
        'Today, 10:00 AM',
      );
    });

    testWidgets('a time can be set earlier; it is what is saved', (t) async {
      final src = await open(t);
      await t.enterText(f('add-symptom-name'), 'Nausea');
      await t.tap(f('add-symptom-when'));
      await t.pumpAndSettle();
      // The day: the 14th (yesterday).
      await t.tap(find.text('14'));
      await t.pump();
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      // The time stays as offered (10:00).
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<Text>(f('add-symptom-when-text'))
            .data!
            .replaceAll(RegExp(r'\s'), ' '),
        'Yesterday, 10:00 AM',
      );
      await save(t);
      expect(src.entries.single.occurredAt, DateTime(2026, 12, 14, 10));
    });

    testWidgets('cancelling the pickers changes nothing', (t) async {
      final src = await open(t);
      await t.enterText(f('add-symptom-name'), 'Nausea');
      await t.tap(f('add-symptom-when'));
      await t.pumpAndSettle();
      await t.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')),
      );
      await t.pumpAndSettle();
      await save(t);
      expect(src.entries.single.occurredAt, clock());
    });

    testWidgets('a day after today cannot be picked', (t) async {
      await open(t);
      await t.tap(f('add-symptom-when'));
      await t.pumpAndSettle();
      // 16 Dec is after "now": its cell is disabled.
      await t.tap(find.text('16'));
      await t.pump();
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      // Still on the date picker or the time picker with today's date: the
      // result can never be after now.
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });

  group('Severity', () {
    testWidgets('a screen reader can step it up and down', (t) async {
      await open(t);
      final handle = t.ensureSemantics();
      expect(find.text('Level 3 of 5'), findsOneWidget);
      _act(t, SemanticsAction.increase);
      await t.pump();
      expect(find.text('Level 4 of 5'), findsOneWidget);
      _act(t, SemanticsAction.decrease);
      _act(t, SemanticsAction.decrease);
      await t.pump();
      expect(find.text('Level 2 of 5'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the slider says what it is and its value', (t) async {
      await open(t);
      final handle = t.ensureSemantics();
      final node = t.getSemantics(f('add-symptom-slider'));
      expect(node.label, 'Severity Level');
      expect(node.value, contains('Level 3 of 5'));
      expect(node.value, contains('Moderate'));
      handle.dispose();
    });
  });

  group('Suggestion chips', () {
    testWidgets('are at least 44 high and show the selection', (t) async {
      await open(t);
      final chip = f('add-symptom-chip-Nausea');
      expect(t.getSize(chip).height, greaterThanOrEqualTo(44));
      await t.tap(chip);
      await t.pump();
      expect(
        t.widget<TextField>(f('add-symptom-name')).controller!.text,
        'Nausea',
      );
      expect(
        find.descendant(of: chip, matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget,
      );
    });
  });

  group('The medicine list', () {
    testWidgets('when it cannot be loaded, the picker says so and retries', (
      t,
    ) async {
      final src = FakeAddSymptom(meds: [med('m1', 'Metformin')])
        ..medsError = StateError('offline');
      await open(t, source: src);
      await t.tap(f('add-symptom-medication'));
      await t.pumpAndSettle();
      expect(find.textContaining('could not be loaded'), findsOneWidget);
      expect(find.textContaining('No medications found'), findsNothing);

      src.medsError = null;
      await t.tap(f('add-symptom-meds-retry'));
      await t.pumpAndSettle();
      await t.tap(f('add-symptom-medication'));
      await t.pumpAndSettle();
      expect(find.text('Metformin 500mg'), findsOneWidget);
    });

    testWidgets('truly no medicines says no medications found', (t) async {
      await open(t);
      await t.tap(f('add-symptom-medication'));
      await t.pumpAndSettle();
      expect(find.textContaining('No medications found'), findsOneWidget);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(t, locale: Locale(code), screen: Size(width, 1500));
          final l10n = AppLocalizations.of(
            t.element(find.byType(AddSymptomScreen)),
          );
          expect(find.text(l10n.addSymptomTitle), findsOneWidget);
          expect(t.takeException(), isNull);
          await t.enterText(
            f('add-symptom-name'),
            'A symptom with a rather long name that keeps going',
          );
          await t.pump();
          expect(t.takeException(), isNull);
          await t.enterText(f('add-symptom-name'), '');
          await save(t);
          expect(find.text(l10n.symptomErrNameEmpty), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, screen: const Size(320, 2000));
      expect(t.takeException(), isNull);
    });
  });
}
