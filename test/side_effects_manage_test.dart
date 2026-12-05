import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/meds/add_symptom_screen.dart';
import 'package:med_remind_app/features/meds/side_effects_data.dart';
import 'package:med_remind_app/features/meds/side_effects_screen.dart';
import 'package:med_remind_app/features/meds/side_effects_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSideEffects implements SideEffectsSource {
  FakeSideEffects(this.entries);

  List<SideEffectEntry> entries;
  Object? deleteError;
  Duration deleteDelay = Duration.zero;
  var loads = 0;
  final deleted = <String>[];
  final notes = <String, String?>{};

  @override
  Future<List<SideEffectEntry>> load(String profileId) async {
    loads++;
    return entries;
  }

  @override
  Future<void> delete(String profileId, String id) async {
    if (deleteDelay > Duration.zero) await Future<void>.delayed(deleteDelay);
    if (deleteError != null) throw deleteError!;
    deleted.add(id);
    entries = [
      for (final e in entries)
        if (e.id != id) e,
    ];
  }

  @override
  Future<void> updateNote(String profileId, String id, String? note) async {
    notes[id] = note;
  }
}

SideEffectEntry entry(
  String id,
  String symptom, {
  String? note,
  String med = 'Metformin 500mg',
  String? medicationId = 'm1',
}) {
  final parts = med.split(' ');
  return SideEffectEntry(
    id: id,
    symptom: symptom,
    medicationId: medicationId,
    medicationName: med.isEmpty ? '' : parts.first,
    medicationStrength: parts.length > 1 ? parts.sublist(1).join(' ') : '',
    severity: 3,
    recordedAt: DateTime.now(),
    note: note,
  );
}

Future<FakeSideEffects> open(
  WidgetTester t,
  List<SideEffectEntry> entries, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 900),
  FakeSideEffects? source,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final fake = source ?? FakeSideEffects(entries);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SideEffectsScreen(key: UniqueKey(), source: fake, profileId: 'p'),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return fake;
}

Finder f(String key) => find.byKey(Key(key));

Future<void> openDetails(WidgetTester t, String id) async {
  await t.tap(f('side-effect-card-$id'));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Medicine line', () {
    testWidgets('a deleted medicine is not "No medication linked"', (t) async {
      await open(t, [entry('a', 'Nausea', med: '', medicationId: 'gone')]);
      expect(find.text('Linked medicine not found'), findsOneWidget);
      expect(find.text('No medication linked'), findsNothing);
    });

    testWidgets('truly unlinked says so', (t) async {
      await open(t, [entry('a', 'Nausea', med: '', medicationId: null)]);
      expect(find.text('No medication linked'), findsOneWidget);
    });
  });

  group('Edit note', () {
    testWidgets('a changed note is saved trimmed and the list is read again', (
      t,
    ) async {
      final src = await open(t, [entry('a', 'Nausea', note: 'old')]);
      final loadsBefore = src.loads;
      await openDetails(t, 'a');
      await t.tap(f('side-effect-edit-note'));
      await t.pumpAndSettle();
      await t.enterText(f('side-effect-note-field'), '  after lunch ');
      await t.tap(f('side-effect-note-save'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(src.notes, {'a': 'after lunch'});
      expect(src.loads, loadsBefore + 1);
      expect(find.byKey(const Key('side-effect-details')), findsNothing);
    });

    testWidgets('an emptied note is removed', (t) async {
      final src = await open(t, [entry('a', 'Nausea', note: 'old')]);
      await openDetails(t, 'a');
      await t.tap(f('side-effect-edit-note'));
      await t.pumpAndSettle();
      await t.enterText(f('side-effect-note-field'), '   ');
      await t.tap(f('side-effect-note-save'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(src.notes, {'a': ''});
    });

    testWidgets('Cancel keeps the sheet and saves nothing', (t) async {
      final src = await open(t, [entry('a', 'Nausea', note: 'old')]);
      await openDetails(t, 'a');
      await t.tap(f('side-effect-edit-note'));
      await t.pumpAndSettle();
      await t.tap(f('side-effect-note-cancel'));
      await t.pumpAndSettle();
      expect(src.notes, isEmpty);
      expect(find.text('old'), findsOneWidget);
    });
  });

  group('Delete', () {
    testWidgets('asks first, naming the entry', (t) async {
      final src = await open(t, [entry('a', 'Nausea')]);
      await openDetails(t, 'a');
      await t.tap(f('side-effect-delete'));
      await t.pumpAndSettle();
      expect(find.text('Delete Nausea?'), findsOneWidget);
      await t.tap(f('side-effect-delete-cancel'));
      await t.pumpAndSettle();
      expect(src.deleted, isEmpty);
      expect(find.byKey(const Key('side-effect-details')), findsOneWidget);
    });

    testWidgets('confirming deletes it, closes the sheet, reads the list', (
      t,
    ) async {
      final src = await open(t, [entry('a', 'Nausea'), entry('b', 'Headache')]);
      final loadsBefore = src.loads;
      await openDetails(t, 'a');
      await t.tap(f('side-effect-delete'));
      await t.pumpAndSettle();
      await t.tap(f('side-effect-delete-confirm'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(src.deleted, ['a']);
      expect(src.loads, loadsBefore + 1);
      expect(find.text('Nausea'), findsNothing);
      expect(find.text('Headache'), findsOneWidget);
      expect(find.text('Entry deleted'), findsOneWidget);
    });

    testWidgets('a refusal is told in plain words, the sheet stays', (t) async {
      final src = FakeSideEffects([entry('a', 'Nausea')])
        ..deleteError = const AppException(
          type: AppExceptionType.permission,
          message: 'raw developer text',
        );
      await open(t, const [], source: src);
      await openDetails(t, 'a');
      await t.tap(f('side-effect-delete'));
      await t.pumpAndSettle();
      await t.tap(f('side-effect-delete-confirm'));
      await t.pumpAndSettle();
      expect(find.textContaining('raw developer'), findsNothing);
      expect(find.byKey(const Key('side-effect-details')), findsOneWidget);
    });

    testWidgets('a slow delete says it is saved on this phone', (t) async {
      final src = FakeSideEffects([entry('a', 'Nausea')])
        ..deleteDelay = const Duration(seconds: 10);
      await open(t, const [], source: src);
      await openDetails(t, 'a');
      await t.tap(f('side-effect-delete'));
      await t.pumpAndSettle();
      await t.tap(f('side-effect-delete-confirm'));
      await t.pump();
      await t.pump(const Duration(seconds: 4));
      final l10n = AppLocalizations.of(
        t.element(find.byType(SideEffectsScreen)),
      );
      expect(find.text(l10n.savedQueuedNotice), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
      await t.pumpAndSettle();
    });
  });

  group('Buttons', () {
    testWidgets('back and add have names; Add keeps the profile', (t) async {
      await open(t, [entry('a', 'Nausea')]);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byTooltip('Add a side effect'), findsOneWidget);
      await t.tap(f('side-effects-add'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      final screen = t.widget<AddSymptomScreen>(find.byType(AddSymptomScreen));
      expect(screen.profileId, 'p');
      // The real Add screen needs Firebase for its medicine list; whatever it
      // complains about is not what is being tested here.
      t.takeException();
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: list, details and edit fit', (t) async {
          await open(
            t,
            [
              entry(
                'a',
                'A symptom with a rather long name',
                note: 'a long note ' * 12,
                med: 'Metformin hydrochloride 500mg extended release',
              ),
            ],
            locale: Locale(code),
            screen: Size(width, 900),
          );
          expect(t.takeException(), isNull);
          await openDetails(t, 'a');
          final l10n = AppLocalizations.of(
            t.element(find.byKey(const Key('side-effect-details'))),
          );
          expect(find.text(l10n.sideEffectsEditNote), findsOneWidget);
          expect(find.text(l10n.sideEffectsDelete), findsOneWidget);
          expect(t.takeException(), isNull);
          await t.tap(f('side-effect-edit-note'));
          await t.pumpAndSettle();
          expect(find.text(l10n.sideEffectsSaveNote), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, [
        entry('a', 'Nausea', note: 'after lunch'),
      ], screen: const Size(320, 900));
      await openDetails(t, 'a');
      expect(t.takeException(), isNull);
    });
  });
}
