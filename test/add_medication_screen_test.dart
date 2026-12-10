import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/add_medication_manual_screen.dart';
import 'package:med_remind_app/features/meds/add_medication_screen.dart';
import 'package:med_remind_app/features/meds/medicine_safety_check.dart'
    show ActiveMedicineNames;
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/drug.dart';

Drug drug(
  String rxcui,
  String name, {
  String? strength,
  String? form,
  List<String> classes = const [],
}) {
  return Drug(
    rxcui: rxcui,
    name: name,
    nameLower: name.toLowerCase(),
    termType: 'SCD',
    strength: strength,
    doseForm: form,
    classIds: classes,
  );
}

final metformin = drug(
  '1',
  'Metformin 500 MG Oral Tablet',
  strength: '500 MG',
  form: 'Tablet',
  classes: ['Biguanides'],
);
final warfarin = drug('2', 'Warfarin', classes: ['Anticoagulants']);

Future<void> open(
  WidgetTester t, {
  DrugSearch? search,
  ActiveMedicineNames? names,
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2400),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AddMedicationScreen(
        profileId: 'p1',
        searchDrugs: search ?? (q) async => [metformin],
        activeMedicineNames: names ?? (_) async => const [],
        allergenNames: (_) async => const [],
      ),
    ),
  );
  await t.pump();
}

Future<void> type(WidgetTester t, String text) async {
  await t.enterText(find.byKey(const Key('add-med-search')), text);
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('search', () {
    testWidgets('results show name, strength and form, nothing invented', (
      t,
    ) async {
      await open(t);
      await type(t, 'metf');
      expect(find.text('Matching Medications (1)'), findsOneWidget);
      expect(find.text('Metformin 500 MG Oral Tablet'), findsOneWidget);
      expect(find.text('500 MG · Tablet'), findsOneWidget);
      // No approval badge, no drug-class badge, no privacy claim.
      expect(find.textContaining('FDA'), findsNothing);
      expect(find.text('Biguanides'), findsNothing);
      expect(find.textContaining('encrypted'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      // The general tip tells the person to check the package.
      expect(find.text('Tip: Check the package'), findsOneWidget);
      expect(find.textContaining('guarantee'), findsNothing);
    });

    testWidgets('the newest search wins over a slower, older one', (t) async {
      final slow = Completer<List<Drug>>();
      await open(
        t,
        search: (q) {
          if (q == 'm') return slow.future;
          return Future.value([warfarin]);
        },
      );
      await type(t, 'm');
      await type(t, 'war');
      expect(find.text('Warfarin'), findsOneWidget);

      slow.complete([metformin]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Warfarin'), findsOneWidget);
      expect(find.text('Metformin 500 MG Oral Tablet'), findsNothing);
    });

    testWidgets('no results: it says so and offers manual entry', (t) async {
      await open(t, search: (q) async => const []);
      await type(t, 'zzz');
      expect(find.byKey(const Key('add-med-no-results')), findsOneWidget);
      expect(find.text('No results for "zzz"'), findsOneWidget);
      expect(find.byKey(const Key('add-med-manual-link')), findsOneWidget);
    });

    testWidgets('a failed search says so (no raw error) and Try again works', (
      t,
    ) async {
      var fail = true;
      await open(
        t,
        search: (q) async {
          if (fail) throw StateError('secret detail');
          return [metformin];
        },
      );
      await type(t, 'metf');
      expect(find.byKey(const Key('add-med-search-failed')), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);

      fail = false;
      await t.tap(find.byKey(const Key('add-med-search-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('add-med-search-failed')), findsNothing);
      expect(find.text('Metformin 500 MG Oral Tablet'), findsOneWidget);
    });

    testWidgets('clearing the box goes back to the start', (t) async {
      await open(t);
      await type(t, 'metf');
      await t.tap(find.byKey(const Key('add-med-clear')));
      await t.pump();
      expect(find.text('Search for a medication'), findsOneWidget);
      expect(find.text('Metformin 500 MG Oral Tablet'), findsNothing);
    });
  });

  group('choosing a result', () {
    Future<void> choose(WidgetTester t) async {
      await type(t, 'metf');
      await t.tap(find.byKey(const Key('add-med-result-1')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    }

    testWidgets('nothing to warn about: the details form opens', (t) async {
      await open(t);
      await choose(t);
      expect(find.byType(AddMedicationManualScreen), findsOneWidget);
    });

    testWidgets('a medicine already taken: the duplicate warning stops it', (
      t,
    ) async {
      await open(t, names: (_) async => ['Metformin 500 MG Oral Tablet']);
      await choose(t);
      expect(find.text('Already Added'), findsOneWidget);
      await t.tap(find.byKey(const Key('warn-back')));
      await t.pumpAndSettle();
      expect(find.byType(AddMedicationManualScreen), findsNothing);
    });

    testWidgets('a known interaction shows the warning; Proceed goes on', (
      t,
    ) async {
      await open(
        t,
        search: (q) async => [warfarin],
        names: (_) async => ['Aspirin'],
      );
      await type(t, 'war');
      await t.tap(find.byKey(const Key('add-med-result-2')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Interaction Warning'), findsOneWidget);
      await t.tap(find.byKey(const Key('warn-proceed')));
      await t.pumpAndSettle();
      expect(find.byType(AddMedicationManualScreen), findsOneWidget);
    });

    testWidgets('medicines that cannot be read: it is NOT skipped silently', (
      t,
    ) async {
      await open(t, names: (_) async => throw StateError('offline'));
      await choose(t);
      expect(find.byKey(const Key('add-med-check-failed')), findsOneWidget);
      expect(find.text('Could not check for interactions'), findsOneWidget);
      expect(find.byType(AddMedicationManualScreen), findsNothing);
    });

    testWidgets('...Cancel stays on the search', (t) async {
      await open(t, names: (_) async => throw StateError('offline'));
      await choose(t);
      await t.tap(find.byKey(const Key('add-med-check-cancel')));
      await t.pumpAndSettle();
      expect(find.byType(AddMedicationManualScreen), findsNothing);
      expect(find.text('Metformin 500 MG Oral Tablet'), findsOneWidget);
    });

    testWidgets('...Try again reads again and then goes on', (t) async {
      var reads = 0;
      await open(
        t,
        names: (_) async {
          reads++;
          if (reads == 1) throw StateError('offline');
          return const [];
        },
      );
      await choose(t);
      await t.tap(find.byKey(const Key('add-med-check-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(reads, 2);
      expect(find.byKey(const Key('add-med-check-failed')), findsNothing);
      expect(find.byType(AddMedicationManualScreen), findsOneWidget);
    });

    testWidgets('...Continue without check goes on, by choice', (t) async {
      await open(t, names: (_) async => throw StateError('offline'));
      await choose(t);
      await t.tap(find.byKey(const Key('add-med-check-skip')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byType(AddMedicationManualScreen), findsOneWidget);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          await open(t, locale: Locale(code), size: size);
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.addMedTitle), findsOneWidget);
          expect(find.text(l10n.addMedEmptyTitle), findsOneWidget);
          expect(find.text(l10n.addMedManualEntry), findsOneWidget);

          await type(t, 'metf');
          expect(find.text(l10n.addMedMatchingCount(1)), findsOneWidget);
          expect(find.text(l10n.addMedTipTitle), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Add Medication'), findsNothing);
            expect(find.text('Tip: Check the package'), findsNothing);
          }
          expect(t.takeException(), isNull);
        });
      }
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: the check-failed dialog is translated', (t) async {
        await open(
          t,
          locale: Locale(code),
          size: const Size(320, 640),
          names: (_) async => throw StateError('offline'),
        );
        await type(t, 'metf');
        await t.tap(find.byKey(const Key('add-med-result-1')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        final l10n = await AppLocalizations.delegate.load(Locale(code));
        expect(find.text(l10n.addMedCheckFailedTitle), findsOneWidget);
        expect(find.text(l10n.addMedCheckSkip), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });

  testWidgets('once the medicine is saved, the add screen closes too', (
    t,
  ) async {
    t.view.physicalSize = const Size(900, 2400);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    String? result;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => AddMedicationScreen(
                    profileId: 'p1',
                    searchDrugs: (q) async => [metformin],
                    activeMedicineNames: (_) async => const [],
                    allergenNames: (_) async => const [],
                  ),
                ),
              );
            },
            child: const Text('start'),
          ),
        ),
      ),
    );
    await t.tap(find.text('start'));
    await t.pumpAndSettle();
    await t.tap(find.text('Manual Entry'));
    await t.pumpAndSettle();
    // The details form saves and closes with the new id.
    Navigator.of(t.element(find.byType(AddMedicationManualScreen))).pop('m9');
    await t.pumpAndSettle();
    expect(find.byType(AddMedicationScreen), findsNothing);
    expect(result, 'm9');
  });
}
