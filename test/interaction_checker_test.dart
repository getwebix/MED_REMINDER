import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/interaction_checker.dart';
import 'package:med_remind_app/features/meds/interaction_warning_data.dart';
import 'package:med_remind_app/features/meds/interaction_warning_screen.dart';
import 'package:med_remind_app/features/meds/add_medication_manual_screen.dart';
import 'package:med_remind_app/features/meds/medicine_safety_check.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/drug.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

void main() {
  safetyCheckTests();
  group('the checker reads the medicine, not the whole text', () {
    test('strength, form and salt words are ignored', () {
      expect(
        InteractionChecker.checkInteractions('Warfarin 5 MG Oral Tablet', [
          'Aspirin 81 MG Oral Tablet',
          'Metformin 500 MG',
        ]),
        ['Aspirin 81 MG Oral Tablet'],
      );
      expect(
        InteractionChecker.checkInteractions('Ibuprofen 400mg', [
          'Warfarin Sodium 5 MG',
        ]),
        ['Warfarin Sodium 5 MG'],
      );
    });

    test('the order does not matter', () {
      expect(InteractionChecker.checkInteractions('Aspirin', ['Warfarin']), [
        'Warfarin',
      ]);
      expect(InteractionChecker.checkInteractions('Warfarin', ['Aspirin']), [
        'Aspirin',
      ]);
    });

    test('brand names count as the generic name', () {
      expect(InteractionChecker.checkInteractions('Coumadin', ['Brufen 400']), [
        'Brufen 400',
      ]);
      expect(InteractionChecker.checkInteractions('Prozac 20 MG', ['Ultram']), [
        'Ultram',
      ]);
    });

    test('a class in the rules matches the medicines of that class', () {
      // SSRIs x MAOIs, through sertraline and phenelzine.
      expect(
        InteractionChecker.checkInteractions('Sertraline 50 MG', [
          'Phenelzine',
        ]),
        ['Phenelzine'],
      );
      // NSAIDs x ACE inhibitors, through naproxen and enalapril.
      expect(
        InteractionChecker.checkInteractions('Naproxen', ['Enalapril 10 MG']),
        ['Enalapril 10 MG'],
      );
    });

    test('"St. John\'s Wort" is read through its punctuation', () {
      expect(
        InteractionChecker.checkInteractions("St. John's Wort", ['Warfarin']),
        ['Warfarin'],
      );
    });

    test('unrelated medicines and part-words do not match', () {
      expect(
        InteractionChecker.checkInteractions('Metformin 500 MG', [
          'Amlodipine 5 MG',
          'Atorvastatin',
        ]),
        isEmpty,
      );
      // "iron" must be a whole word.
      expect(
        InteractionChecker.checkInteractions('Levothyroxine', ['Ironwood']),
        isEmpty,
      );
      expect(InteractionChecker.checkInteractions('Aspirin', []), isEmpty);
    });

    test('things that are not medicines are no longer in the rules', () {
      expect(
        InteractionChecker.checkInteractions('Insulin Glargine', [
          'Alcohol',
          'Grapefruit juice',
        ]),
        isEmpty,
      );
    });
  });

  group('severity', () {
    test('severe when any of them is severe, else moderate', () {
      expect(
        InteractionChecker.getSeverity('Warfarin', ['Metformin', 'Aspirin']),
        InteractionSeverity.severe,
      );
      expect(
        InteractionChecker.getSeverity('Fluoxetine', ['Tramadol']),
        InteractionSeverity.moderate,
      );
    });

    test('the warning carries the facts, and is null with no interaction', () {
      final data = InteractionChecker.buildWarningData('Warfarin 5 MG', [
        'Aspirin',
      ])!;
      expect(data.kind, InteractionWarningKind.interaction);
      expect(data.drugName, 'Warfarin 5 MG');
      expect(data.others, ['Aspirin']);
      expect(data.severity, InteractionSeverity.severe);
      expect(InteractionChecker.buildWarningData('Warfarin', []), isNull);
    });
  });

  group('duplicates', () {
    test('the same medicine in another strength, form or brand', () {
      expect(
        InteractionChecker.checkDuplicate('Metformin 500 MG Oral Tablet', [
          'Metformin 850 MG',
        ]),
        isTrue,
      );
      expect(
        InteractionChecker.checkDuplicate('Glucophage 500 MG', ['Metformin']),
        isTrue,
      );
      expect(
        InteractionChecker.checkDuplicate('Metformin', ['  METFORMIN ']),
        isTrue,
      );
    });

    test('another medicine is not a duplicate', () {
      expect(
        InteractionChecker.checkDuplicate('Metformin', [
          'Metoprolol',
          'Amlodipine',
        ]),
        isFalse,
      );
      expect(InteractionChecker.checkDuplicate('', ['Metformin']), isFalse);
      expect(InteractionChecker.checkDuplicate('Metformin', []), isFalse);
    });

    test('baseName strips what is not the medicine', () {
      expect(
        InteractionChecker.baseName('Warfarin Sodium 5 MG Oral Tablet'),
        'warfarin sodium',
      );
      expect(InteractionChecker.baseName('Brufen 400mg'), 'ibuprofen');
    });
  });

  group('the warning screen', () {
    Future<InteractionWarningAction?> open(
      WidgetTester t,
      InteractionWarningData data, {
      Locale locale = const Locale('en'),
      Size size = const Size(900, 2400),
      bool tapProceed = false,
      bool tapBack = false,
    }) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      InteractionWarningAction? result;
      await t.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () async {
                result = await Navigator.of(context)
                    .push<InteractionWarningAction>(
                      MaterialPageRoute(
                        builder: (_) => InteractionWarningScreen(data: data),
                      ),
                    );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      if (tapProceed) {
        await t.tap(find.byKey(const Key('warn-proceed')));
        await t.pumpAndSettle();
      }
      if (tapBack) {
        await t.tap(find.byKey(const Key('warn-back')));
        await t.pumpAndSettle();
      }
      return result;
    }

    const interaction = InteractionWarningData(
      kind: InteractionWarningKind.interaction,
      drugName: 'Warfarin 5 MG Oral Tablet',
      severity: InteractionSeverity.severe,
      others: ['Aspirin 81 MG', 'Ibuprofen'],
    );

    testWidgets('an interaction: who, why, severity, and the limits', (
      t,
    ) async {
      await open(t, interaction);
      expect(find.text('Interaction Warning'), findsOneWidget);
      expect(find.text('Possible Drug Interaction'), findsOneWidget);
      expect(find.text('Severe interaction'), findsOneWidget);
      expect(find.text('Warfarin 5 MG Oral Tablet'), findsOneWidget);
      expect(find.text('Aspirin 81 MG'), findsOneWidget);
      expect(
        t.widget<Text>(find.byKey(const Key('warn-explanation'))).data,
        'Warfarin 5 MG Oral Tablet may interact with Aspirin 81 MG, Ibuprofen. '
        'Taking them together could cause unexpected side effects.',
      );
      // It says that it is not a complete check.
      expect(
        t.widget<Text>(find.byKey(const Key('warn-disclaimer'))).data,
        contains('no warning does not mean there is no risk'),
      );
    });

    testWidgets('nothing made up: no mock medicines, no form, no slogan', (
      t,
    ) async {
      await open(t, interaction);
      expect(
        find.textContaining('Oral Tablet'),
        findsNWidgets(2),
        reason: 'only inside the real name: the chip and the sentence',
      );
      expect(find.text('Metformin HCl'), findsNothing);
      expect(find.text('Amlodipine Besylate'), findsNothing);
      expect(find.textContaining('safety always comes first'), findsNothing);
      expect(find.text('Search prescription or OTC...'), findsNothing);
    });

    testWidgets('a duplicate has its own words and no severity', (t) async {
      await open(t, const InteractionWarningData.duplicate('Metformin'));
      expect(find.text('Already Added'), findsOneWidget);
      expect(
        find.text('This medicine is already in your list'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('warn-severity')), findsNothing);
      expect(find.text('Add It Anyway'), findsOneWidget);
    });

    testWidgets('the buttons return what was chosen; closing returns null', (
      t,
    ) async {
      expect(
        await open(t, interaction, tapProceed: true),
        InteractionWarningAction.proceed,
      );
      expect(
        await open(t, interaction, tapBack: true),
        InteractionWarningAction.goBack,
      );
    });

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        for (final kind in ['interaction', 'duplicate']) {
          testWidgets('$kind $code ${size.width.toInt()}', (t) async {
            await open(
              t,
              kind == 'interaction'
                  ? interaction
                  : const InteractionWarningData.duplicate(
                      'Metformin 500 MG Oral Tablet',
                    ),
              locale: Locale(code),
              size: size,
            );
            final l10n = await AppLocalizations.delegate.load(Locale(code));
            expect(find.text(l10n.warnDisclaimer), findsOneWidget);
            expect(find.text(l10n.warnGoBack), findsOneWidget);
            expect(
              find.text(
                kind == 'interaction'
                    ? l10n.warnProceed
                    : l10n.warnProceedDuplicate,
              ),
              findsOneWidget,
            );
            if (code != 'en') {
              expect(find.text('Go Back'), findsNothing);
              expect(find.textContaining('not medical advice'), findsNothing);
            }
            expect(t.takeException(), isNull);
          });
        }
      }
    }
  });
}

// ---------------------------------------------------------------------------
// The check on a typed or scanned medicine (the details form)
// ---------------------------------------------------------------------------

void safetyCheckTests() {
  group('the details form checks a typed medicine before saving', () {
    final schedule = Schedule(
      type: ScheduleType.daily,
      times: const ['08:00'],
      startDate: DateTime(2026, 11, 20),
    );

    Future<List<Medication>> openForm(
      WidgetTester t, {
      Drug? drug,
      required ActiveMedicineNames names,
    }) async {
      t.view.physicalSize = const Size(900, 3000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final created = <Medication>[];
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: const Key('open'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AddMedicationManualScreen(
                      profileId: 'p1',
                      preselectedDrug: drug,
                      initialSchedule: schedule,
                      uidProvider: () => 'u1',
                      activeMedicineNames: names,
                      allergenNames: (_) async => const [],
                      onCreate: (m) async {
                        created.add(m);
                        return 'new1';
                      },
                      onSetStock: (_, _, _) async {},
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      return created;
    }

    Future<void> typeAndSave(WidgetTester t, String name) async {
      await t.enterText(find.byKey(const Key('med-form-name')), name);
      await t.tap(find.byKey(const Key('med-form-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    }

    testWidgets('a typed medicine with a known interaction shows the warning', (
      t,
    ) async {
      final created = await openForm(t, names: (_) async => ['Aspirin 81 MG']);
      await typeAndSave(t, 'Warfarin');
      expect(find.text('Interaction Warning'), findsOneWidget);
      expect(created, isEmpty, reason: 'nothing is saved before the choice');

      await t.tap(find.byKey(const Key('warn-back')));
      await t.pumpAndSettle();
      expect(created, isEmpty);
      expect(
        find.byKey(const Key('med-form-save')),
        findsOneWidget,
        reason: 'still on the form',
      );

      await t.tap(find.byKey(const Key('med-form-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const Key('warn-proceed')));
      await t.pumpAndSettle();
      expect(created.single.name, 'Warfarin');
    });

    testWidgets('a typed duplicate shows the duplicate warning', (t) async {
      final created = await openForm(
        t,
        names: (_) async => ['Metformin 500 MG Oral Tablet'],
      );
      await typeAndSave(t, 'Metformin');
      expect(find.text('Already Added'), findsOneWidget);
      await t.tap(find.byKey(const Key('warn-back')));
      await t.pumpAndSettle();
      expect(created, isEmpty);
    });

    testWidgets('nothing found: it just saves', (t) async {
      final created = await openForm(t, names: (_) async => ['Aspirin']);
      await typeAndSave(t, 'Amlodipine');
      await t.pumpAndSettle();
      expect(created.single.name, 'Amlodipine');
    });

    testWidgets('a medicine picked from the catalog is not checked again', (
      t,
    ) async {
      var reads = 0;
      final created = await openForm(
        t,
        drug: Drug(
          rxcui: '1',
          name: 'Warfarin 5 MG Oral Tablet',
          nameLower: 'warfarin 5 mg oral tablet',
          termType: 'SCD',
        ),
        names: (_) async {
          reads++;
          return ['Aspirin'];
        },
      );
      await t.tap(find.byKey(const Key('med-form-save')));
      await t.pumpAndSettle();
      expect(reads, 0);
      expect(created.single.name, 'Warfarin 5 MG Oral Tablet');
    });

    testWidgets('a picked medicine whose name was changed is checked', (
      t,
    ) async {
      final created = await openForm(
        t,
        drug: Drug(
          rxcui: '1',
          name: 'Amlodipine',
          nameLower: 'amlodipine',
          termType: 'IN',
        ),
        names: (_) async => ['Aspirin'],
      );
      await typeAndSave(t, 'Warfarin');
      expect(find.text('Interaction Warning'), findsOneWidget);
      expect(created, isEmpty);
    });

    testWidgets('medicines that cannot be read: told, never skipped silently', (
      t,
    ) async {
      final created = await openForm(
        t,
        names: (_) async => throw StateError('offline'),
      );
      await typeAndSave(t, 'Warfarin');
      expect(find.byKey(const Key('add-med-check-failed')), findsOneWidget);
      expect(created, isEmpty);

      await t.tap(find.byKey(const Key('add-med-check-cancel')));
      await t.pumpAndSettle();
      expect(created, isEmpty);

      await t.tap(find.byKey(const Key('med-form-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const Key('add-med-check-skip')));
      await t.pumpAndSettle();
      expect(created.single.name, 'Warfarin');
    });
  });
}
