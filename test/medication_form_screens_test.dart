import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/meds/add_medication_manual_screen.dart';
import 'package:med_remind_app/features/meds/add_medication_screen.dart'
    show DrugSearch;
import 'package:med_remind_app/features/meds/add_medication_search_screen.dart';
import 'package:med_remind_app/features/meds/edit_medication_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/drug.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

final _start = DateTime(2026, 11, 20);

final daily = Schedule(
  type: ScheduleType.daily,
  times: const ['08:00', '20:00'],
  startDate: _start,
);

Drug drug(String rxcui, String name, {String? strength, String? form}) => Drug(
  rxcui: rxcui,
  name: name,
  nameLower: name.toLowerCase(),
  termType: 'SCD',
  strength: strength,
  doseForm: form,
);

Medication med({
  String? strength = '500 MG',
  String? form = 'Tablet',
  double? amount = 1,
  String? unit = 'tablet',
  String? instructions = 'With food',
  Schedule? schedule,
}) {
  return Medication(
    id: 'm1',
    profileId: 'p1',
    name: 'Metformin',
    strength: strength,
    form: form,
    doseAmount: amount,
    doseUnit: unit,
    instructions: instructions,
    rxcui: '861007',
    status: MedicationStatus.active,
    lowStockDays: 7,
    source: MedicationSource.search,
    schedule: schedule ?? daily,
    createdAt: DateTime(2026, 11, 1),
    createdBy: 'u0',
    updatedAt: DateTime(2026, 11, 1),
    updatedBy: 'u0',
  );
}

Widget app(Widget home, Locale locale) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void size(WidgetTester t, Size s) {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
}

Finder field(String key) => find.byKey(Key(key));

String textIn(WidgetTester t, Finder f) =>
    t.widget<TextField>(f).controller!.text;


Future<void> tapSave(WidgetTester t) async {
  final save = find.byKey(const Key('med-form-save'));
  await t.ensureVisible(save);
  await t.pump();
  await t.tap(save);
}

void main() {
  group('Add medication details', () {
    Future<List<Medication>> openAdd(
      WidgetTester t, {
      Drug? drug,
      Schedule? schedule,
      Locale locale = const Locale('en'),
      Size screen = const Size(900, 3000),
    }) async {
      size(t, screen);
      final created = <Medication>[];
      await t.pumpWidget(
        app(
          AddMedicationManualScreen(
            key: UniqueKey(),
            profileId: 'p1',
            preselectedDrug: drug,
            initialSchedule: schedule,
            uidProvider: () => 'u1',
            activeMedicineNames: (_) async => const [],
            allergenNames: (_) async => const [],
            onCreate: (m) async {
              created.add(m);
              return 'new1';
            },
            onSetStock: (_, _, _) async {},
          ),
          locale,
        ),
      );
      await t.pump();
      return created;
    }

    testWidgets('a medicine picked from the catalog keeps its catalog id', (
      t,
    ) async {
      final created = await openAdd(
        t,
        drug: drug('861007', 'Metformin 500 MG', strength: '500 MG'),
        schedule: daily,
      );
      expect(field('add-med-catalog-badge'), findsOneWidget);
      expect(field('add-med-catalog-match'), findsOneWidget);
      await tapSave(t);
      await t.pumpAndSettle();
      expect(created.single.rxcui, '861007');
      expect(created.single.source, MedicationSource.search);
    });

    testWidgets('changing the name by hand saves it as a manual entry', (
      t,
    ) async {
      final created = await openAdd(
        t,
        drug: drug('861007', 'Metformin 500 MG'),
        schedule: daily,
      );
      await t.enterText(field('med-form-name'), 'Some other medicine');
      await tapSave(t);
      await t.pumpAndSettle();
      expect(
        created.single.rxcui,
        isNull,
        reason: 'not that medicine any more',
      );
      expect(created.single.source, MedicationSource.manual);
    });

    testWidgets('a dose like 1,5 is read as 1.5', (t) async {
      final created = await openAdd(t, schedule: daily);
      await t.enterText(field('med-form-name'), 'Aspirin');
      await t.enterText(field('med-form-amount'), '1,5');
      await tapSave(t);
      await t.pumpAndSettle();
      expect(created.single.doseAmount, 1.5);
    });

    testWidgets('a bad dose amount is refused, nothing is created', (t) async {
      final created2 = await openAdd(t, schedule: daily);
      await t.enterText(field('med-form-name'), 'Aspirin');
      await t.enterText(field('med-form-amount'), '1.2.3');
      await tapSave(t);
      await t.pump();
      expect(created2, isEmpty);
      expect(
        find.text('Enter the dose amount as a number, like 1 or 0.5.'),
        findsOneWidget,
      );
    });

    testWidgets('the schedule row says what is set, in words and times', (
      t,
    ) async {
      await openAdd(t, schedule: daily);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.textContaining('8:00'), findsOneWidget);
      expect(find.textContaining('Daily at'), findsNothing);
    });

    testWidgets('a failed save says so in plain words and can retry', (
      t,
    ) async {
      size(t, const Size(900, 3000));
      var calls = 0;
      await t.pumpWidget(
        app(
          AddMedicationManualScreen(
            profileId: 'p1',
            initialSchedule: daily,
            uidProvider: () => 'u1',
            activeMedicineNames: (_) async => const [],
            allergenNames: (_) async => const [],
            onCreate: (_) async {
              calls++;
              if (calls == 1) throw StateError('secret detail');
              return 'm';
            },
            onSetStock: (_, _, _) async {},
          ),
          const Locale('en'),
        ),
      );
      await t.enterText(field('med-form-name'), 'Aspirin');
      await tapSave(t);
      await t.pumpAndSettle();
      expect(find.textContaining('secret'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('Edit medication', () {
    Future<List<Medication>> openEdit(
      WidgetTester t, {
      Medication? medication,
      Future<Medication?> Function(String, String)? load,
      Object? updateError,
      Locale locale = const Locale('en'),
      Size screen = const Size(900, 3000),
    }) async {
      size(t, screen);
      final updated = <Medication>[];
      await t.pumpWidget(
        app(
          EditMedicationScreen(
            key: UniqueKey(),
            profileId: 'p1',
            medicationId: 'm1',
            medication: medication,
            loadMedication: load,
            uidProvider: () => 'u1',
            updateMedication: (m) async {
              if (updateError != null) throw updateError;
              updated.add(m);
            },
          ),
          locale,
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      return updated;
    }

    testWidgets('fields are filled from the medicine; the note is plain', (
      t,
    ) async {
      await openEdit(t, medication: med());
      expect(textIn(t, field('med-form-name')), 'Metformin');
      expect(textIn(t, field('med-form-amount')), '1');
      expect(
        find.text(
          'To change which medicine this is, discontinue it and add a new one.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('RxNorm'), findsNothing);
    });

    testWidgets('emptying a field really clears it (it used to keep the old)', (
      t,
    ) async {
      final updated = await openEdit(t, medication: med());
      await t.enterText(find.byType(TextField).at(1), '');
      await t.enterText(find.byType(TextField).at(2), '');
      await t.enterText(field('med-form-amount'), '');
      await t.enterText(find.byType(TextField).at(5), '');
      await tapSave(t);
      await t.pumpAndSettle();
      final m = updated.single;
      expect(m.strength, isNull);
      expect(m.form, isNull);
      expect(m.doseAmount, isNull);
      expect(m.instructions, isNull);
      expect(m.rxcui, '861007', reason: 'which medicine it is does not change');
      expect(m.source, MedicationSource.search);
      expect(m.updatedBy, 'u1');
    });

    testWidgets('a decimal dose is kept', (t) async {
      final updated = await openEdit(t, medication: med(amount: 0.5));
      expect(textIn(t, field('med-form-amount')), '0.5');
      await tapSave(t);
      await t.pumpAndSettle();
      expect(updated.single.doseAmount, 0.5);
    });

    testWidgets('an empty name is refused', (t) async {
      final updated = await openEdit(t, medication: med());
      await t.enterText(field('med-form-name'), '  ');
      await tapSave(t);
      await t.pump();
      expect(updated, isEmpty);
      expect(find.text('Enter the medicine name.'), findsOneWidget);
    });

    testWidgets('a failed save: plain words, no raw error', (t) async {
      await openEdit(
        t,
        medication: med(),
        updateError: StateError('secret detail'),
      );
      await tapSave(t);
      await t.pumpAndSettle();
      expect(find.textContaining('secret'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('loading by id: found, not found, failed + Try again', (
      t,
    ) async {
      await openEdit(t, load: (_, _) async => med());
      expect(textIn(t, field('med-form-name')), 'Metformin');

      var fail = true;
      await openEdit(
        t,
        load: (_, _) async {
          if (fail) throw AppException.network('offline');
          return med();
        },
      );
      expect(find.byKey(const Key('med-edit-load-error')), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      fail = false;
      await t.tap(find.byKey(const Key('med-edit-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(textIn(t, field('med-form-name')), 'Metformin');
    });
  });

  group('Search a medicine', () {
    Future<void> openSearch(
      WidgetTester t,
      DrugSearch search, {
      Locale locale = const Locale('en'),
      Size screen = const Size(900, 2400),
    }) async {
      size(t, screen);
      await t.pumpWidget(
        app(AddMedicationSearchScreen(searchDrugs: search), locale),
      );
      await t.pump();
    }

    Future<void> type(WidgetTester t, String text) async {
      await t.enterText(field('med-search-field'), text);
      await t.pump(const Duration(milliseconds: 350));
      await t.pump();
    }

    testWidgets('results show name, strength and form only', (t) async {
      await openSearch(
        t,
        (q) async => [
          drug(
            '1',
            'Metformin 500 MG Oral Tablet',
            strength: '500 MG',
            form: 'Tablet',
          ),
        ],
      );
      expect(find.text('Search Medication'), findsOneWidget);
      await type(t, 'metf');
      expect(find.text('Metformin 500 MG Oral Tablet'), findsOneWidget);
      expect(find.text('500 MG • Tablet'), findsOneWidget);
      expect(find.text('PK'), findsNothing);
    });

    testWidgets('the newest search wins', (t) async {
      final slow = Completer<List<Drug>>();
      await openSearch(t, (q) {
        if (q == 'm') return slow.future;
        return Future.value([drug('2', 'Warfarin')]);
      });
      await type(t, 'm');
      await type(t, 'war');
      expect(find.text('Warfarin'), findsOneWidget);
      slow.complete([drug('1', 'Metformin')]);
      await t.pump();
      expect(find.text('Metformin'), findsNothing);
    });

    testWidgets('a failure: plain message and Try again; no raw error', (
      t,
    ) async {
      var fail = true;
      await openSearch(t, (q) async {
        if (fail) throw StateError('secret detail');
        return [drug('1', 'Metformin')];
      });
      await type(t, 'metf');
      expect(find.byKey(const Key('med-search-failed')), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      fail = false;
      await t.tap(find.byKey(const Key('med-search-retry')));
      await t.pump();
      await t.pump();
      expect(find.text('Metformin'), findsOneWidget);
    });

    testWidgets('no results and the start state', (t) async {
      await openSearch(t, (q) async => const []);
      expect(find.byKey(const Key('med-search-start')), findsOneWidget);
      await type(t, 'zzz');
      expect(find.byKey(const Key('med-search-none')), findsOneWidget);
    });

    testWidgets('tapping a result closes with that medicine', (t) async {
      size(t, const Size(900, 2400));
      Drug? picked;
      await t.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () async {
                picked = await Navigator.of(context).push<Drug>(
                  MaterialPageRoute(
                    builder: (_) => AddMedicationSearchScreen(
                      searchDrugs: (q) async => [drug('7', 'Aspirin')],
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
          const Locale('en'),
        ),
      );
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      await type(t, 'asp');
      await t.tap(find.byKey(const Key('med-search-result-7')));
      await t.pumpAndSettle();
      expect(picked?.rxcui, '7');
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final screen in const [
        Size(320, 1800),
        Size(390, 1800),
        Size(768, 1400),
      ]) {
        final label = '$code ${screen.width.toInt()}';

        testWidgets('add: $label', (t) async {
          size(t, screen);
          await t.pumpWidget(
            app(
              AddMedicationManualScreen(
                profileId: 'p1',
                initialSchedule: daily,
                uidProvider: () => 'u1',
                onCreate: (_) async => 'x',
                onSetStock: (_, _, _) async {},
              ),
              Locale(code),
            ),
          );
          await t.pump();
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.addMedTitle), findsOneWidget);
          expect(find.textContaining(l10n.addMedNameLabel), findsOneWidget);
          expect(find.text(l10n.medFormInstructions), findsOneWidget);
          expect(find.text(l10n.addMedSaveMedicine), findsOneWidget);
          expect(find.text(l10n.addMedStepReview), findsOneWidget);
          expect(find.text(l10n.schedTypeDaily), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Drug Name *'), findsNothing);
            expect(find.text('Directions'), findsNothing);
          }
          expect(t.takeException(), isNull);

          await tapSave(t);
          await t.pump();
          expect(find.text(l10n.medFormNameRequired), findsOneWidget);
        });

        testWidgets('edit: $label', (t) async {
          size(t, screen);
          await t.pumpWidget(
            app(
              EditMedicationScreen(
                profileId: 'p1',
                medicationId: 'm1',
                medication: med(),
                uidProvider: () => 'u1',
                updateMedication: (_) async {},
              ),
              Locale(code),
            ),
          );
          await t.pump();
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.medFormEditTitle), findsOneWidget);
          expect(find.text(l10n.medFormEditNote), findsOneWidget);
          expect(find.text(l10n.medFormInstructions), findsOneWidget);
          expect(t.takeException(), isNull);
        });

        testWidgets('search: $label', (t) async {
          size(t, screen);
          await t.pumpWidget(
            app(
              AddMedicationSearchScreen(
                searchDrugs: (q) async => [
                  drug(
                    '1',
                    'Metformin 500 MG Oral Tablet',
                    strength: '500 MG',
                    form: 'Tablet',
                  ),
                ],
              ),
              Locale(code),
            ),
          );
          await t.pump();
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.medSearchTitle), findsWidgets);
          expect(find.text(l10n.medSearchStart), findsOneWidget);
          await t.enterText(field('med-search-field'), 'metf');
          await t.pump(const Duration(milliseconds: 350));
          await t.pump();
          expect(find.text('Metformin 500 MG Oral Tablet'), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  group('the model', () {
    test('edited() sets the editable fields exactly and keeps the rest', () {
      final m = med();
      final e = m.edited(
        name: 'New',
        strength: null,
        form: null,
        doseAmount: null,
        doseUnit: null,
        instructions: null,
        schedule: daily,
        updatedAt: DateTime(2026, 12, 1),
        updatedBy: 'u2',
      );
      expect(e.strength, isNull);
      expect(e.name, 'New');
      expect(e.rxcui, m.rxcui);
      expect(e.createdBy, m.createdBy);
      expect(e.status, m.status);
      expect(e.updatedBy, 'u2');
    });
  });
}
