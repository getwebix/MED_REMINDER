import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/allergies_data.dart';
import 'package:med_remind_app/features/meds/allergies_screen.dart';
import 'package:med_remind_app/features/meds/allergies_source.dart';
import 'package:med_remind_app/features/meds/allergy_match.dart';
import 'package:med_remind_app/features/meds/medicine_safety_check.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/allergy.dart';

class FakeAllergies implements AllergiesSource {
  FakeAllergies([this.records = const []]);

  final List<AllergyRecord> records;
  final saved = <Map<String, Object?>>[];

  @override
  Stream<List<AllergyRecord>> watch(String profileId) async* {
    yield records;
  }

  @override
  Future<void> save({
    required String profileId,
    String? id,
    required String name,
    required AllergyCategory category,
    required AllergySeverity severity,
    required String symptoms,
  }) async {
    saved.add({'id': id, 'name': name, 'symptoms': symptoms});
  }

  @override
  Future<void> remove({required String profileId, required String id}) async {}
}

AllergyRecord record(String id, String name) => AllergyRecord(
  id: id,
  name: name,
  category: AllergyCategory.medication,
  severity: AllergySeverity.high,
  symptoms: 'rash',
  addedAt: DateTime(2026, 11, 1),
);

/// Runs the safety check from a button and records what it returned.
Future<List<bool>> runCheck(
  WidgetTester t, {
  required String drug,
  List<String> taking = const [],
  required List<String> allergies,
  Locale locale = const Locale('en'),
  Future<List<String>> Function(String)? allergyReader,
}) async {
  t.view.physicalSize = const Size(900, 1800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final results = <bool>[];
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('go'),
              onPressed: () async {
                results.add(
                  await runMedicineSafetyCheck(
                    context,
                    profileId: 'p',
                    drugName: drug,
                    read: (_) async => taking,
                    allergens: allergyReader ?? (_) async => allergies,
                  ),
                );
              },
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('go')));
  await t.pumpAndSettle();
  return results;
}

void main() {
  group('AllergyMatcher', () {
    test('the same medicine, whatever the strength, form or brand', () {
      expect(
        AllergyMatcher.matches('Aspirin', 'Aspirin 81 MG Oral Tablet'),
        true,
      );
      expect(AllergyMatcher.matches('aspirin', 'ASPIRIN'), true);
      expect(
        AllergyMatcher.matches('Metformin', 'Glucophage 500 MG Tablet'),
        true,
      );
      expect(
        AllergyMatcher.matches('Warfarin 5 mg', 'Warfarin'),
        true,
        reason: 'the allergy may have been typed with the strength',
      );
    });

    test('all words of the shorter name are in the longer one', () {
      expect(
        AllergyMatcher.matches('Penicillin', 'Penicillin V Potassium'),
        true,
      );
    });

    test('a different medicine does not match', () {
      expect(AllergyMatcher.matches('Aspirin', 'Ibuprofen 200 MG'), false);
      expect(AllergyMatcher.matches('Penicillin', 'Amoxicillin'), false);
      expect(AllergyMatcher.matches('Folic acid', 'Ascorbic acid'), false);
    });

    test('empty and very short names never match', () {
      expect(AllergyMatcher.matches('', 'Aspirin'), false);
      expect(AllergyMatcher.matches('Aspirin', '  '), false);
      expect(AllergyMatcher.matches('a', 'Aspirin a'), false);
    });

    test('matching returns the allergens as written, skipping blanks', () {
      expect(
        AllergyMatcher.matching(['Peanuts', ' aspirin ', ''], 'Aspirin 81 MG'),
        ['aspirin'],
      );
    });
  });

  group('Allergy date reading', () {
    test('a server timestamp-like object, text and missing dates are read', () {
      final withToDate = Allergy.fromMap('x', {
        'name': 'A',
        'createdAt': _Stamp(DateTime(2026, 12, 1)),
      });
      expect(withToDate.createdAt, DateTime(2026, 12, 1));
      expect(Allergy.fromMap('x', {'name': 'A'}).name, 'A');
      expect(
        Allergy.fromMap('x', {
          'name': 'A',
          'createdAt': '2026-01-02T00:00:00',
        }).createdAt,
        DateTime(2026, 1, 2),
      );
      expect(
        Allergy.fromMap('x', {
          'name': 'A',
          'addedAt': _Stamp(DateTime(2026, 5, 5)),
        }).createdAt,
        DateTime(2026, 5, 5),
      );
      // Not a date: no crash.
      expect(Allergy.fromMap('x', {'name': 'A', 'createdAt': 7}).name, 'A');
    });
  });

  group('The allergy check when adding a medicine', () {
    testWidgets('a matching name shows the allergy warning', (t) async {
      final r = await runCheck(
        t,
        drug: 'Aspirin 81 MG Oral Tablet',
        allergies: ['Aspirin'],
      );
      expect(find.text('Allergy Warning'), findsOneWidget);
      expect(
        find.textContaining('matches an allergy on file: Aspirin'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('warn-severity')), findsNothing);
      expect(r, isEmpty, reason: 'waiting for the choice');
    });

    testWidgets('Go back stops the add', (t) async {
      final r = await runCheck(t, drug: 'Aspirin', allergies: ['Aspirin']);
      await t.tap(find.byKey(const Key('warn-back')));
      await t.pumpAndSettle();
      expect(r, [false]);
    });

    testWidgets('the person can go on anyway', (t) async {
      final r = await runCheck(t, drug: 'Aspirin', allergies: ['Aspirin']);
      await t.tap(find.byKey(const Key('warn-proceed')));
      await t.pumpAndSettle();
      expect(r, [true]);
    });

    testWidgets('no matching allergy: nothing is shown', (t) async {
      final r = await runCheck(t, drug: 'Ibuprofen', allergies: ['Aspirin']);
      expect(find.text('Allergy Warning'), findsNothing);
      expect(r, [true]);
    });

    testWidgets('the allergy warning comes before an interaction one', (
      t,
    ) async {
      final r = await runCheck(
        t,
        drug: 'Warfarin',
        taking: ['Aspirin'],
        allergies: ['Warfarin'],
      );
      expect(find.text('Allergy Warning'), findsOneWidget);
      await t.tap(find.byKey(const Key('warn-proceed')));
      await t.pumpAndSettle();
      expect(find.text('Interaction Warning'), findsOneWidget);
      await t.tap(find.byKey(const Key('warn-proceed')));
      await t.pumpAndSettle();
      expect(r, [true]);
    });

    testWidgets('allergies that cannot be read: told, never skipped silently', (
      t,
    ) async {
      final r = await runCheck(
        t,
        drug: 'Aspirin',
        allergies: const [],
        allergyReader: (_) async => throw StateError('offline'),
      );
      expect(find.byKey(const Key('add-med-check-failed')), findsOneWidget);
      await t.tap(find.byKey(const Key('add-med-check-cancel')));
      await t.pumpAndSettle();
      expect(r, [false]);
    });

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: the allergy warning is in the language', (t) async {
        await runCheck(
          t,
          drug: 'Aspirin 81 MG Oral Tablet',
          allergies: ['Aspirin'],
          locale: Locale(code),
        );
        final l10n = AppLocalizations.of(
          t.element(find.byKey(const Key('warn-explanation'))),
        );
        expect(find.text(l10n.warnTitleAllergy), findsOneWidget);
        expect(find.text(l10n.warnCardAllergy), findsOneWidget);
        expect(
          find.text(
            l10n.warnExplainAllergy('Aspirin 81 MG Oral Tablet', 'Aspirin'),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.warnDisclaimerAllergy), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });

  group('Allergies screen', () {
    Future<void> open(
      WidgetTester t,
      List<AllergyRecord> records, {
      Size screen = const Size(390, 900),
      Locale locale = const Locale('en'),
    }) async {
      t.view.physicalSize = screen * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AllergiesScreen(
            key: UniqueKey(),
            source: FakeAllergies(records),
            profileId: 'p',
          ),
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
    }

    testWidgets('the note says what is checked and what is not', (t) async {
      await open(t, [record('a', 'Aspirin')]);
      expect(find.textContaining('by name'), findsOneWidget);
      expect(find.textContaining('Related medicines'), findsOneWidget);
    });

    testWidgets('the cards and buttons are real buttons with names', (t) async {
      await open(t, [record('a', 'Aspirin')]);
      expect(find.byKey(const Key('allergy-card-a')), findsOneWidget);
      expect(find.byKey(const Key('allergy-add')), findsOneWidget);
      expect(find.byTooltip('Back'), findsOneWidget);
    });

    testWidgets('the edit sheet closes with a named button', (t) async {
      await open(t, [record('a', 'Aspirin')]);
      await t.tap(find.byKey(const Key('allergy-card-a')));
      await t.pumpAndSettle();
      expect(find.byTooltip('Close'), findsOneWidget);
      await t.tap(find.byKey(const Key('allergy-sheet-close')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('allergy-name')), findsNothing);
    });

    testWidgets('the fields stop at the most the rules accept', (t) async {
      await open(t, [record('a', 'Aspirin')]);
      await t.tap(find.byKey(const Key('allergy-card-a')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('allergy-name')), 'x' * 150);
      expect(
        t
            .widget<TextField>(find.byKey(const Key('allergy-name')))
            .controller!
            .text
            .length,
        100,
      );
      await t.enterText(find.byKey(const Key('allergy-symptoms')), 'y' * 600);
      expect(
        t
            .widget<TextField>(find.byKey(const Key('allergy-symptoms')))
            .controller!
            .text
            .length,
        500,
      );
    });

    testWidgets('the chosen severity is announced as selected', (t) async {
      await open(t, [record('a', 'Aspirin')]);
      await t.tap(find.byKey(const Key('allergy-card-a')));
      await t.pumpAndSettle();
      final handle = t.ensureSemantics();
      final node = t.getSemantics(
        find.byKey(const Key('allergy-severity-high')),
      );
      expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
      handle.dispose();
    });

    testWidgets('save still works with the new button', (t) async {
      final source = FakeAllergies([record('a', 'Aspirin')]);
      t.view.physicalSize = const Size(780, 1800);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AllergiesScreen(source: source, profileId: 'p'),
        ),
      );
      await t.pump();
      await t.tap(find.byKey(const Key('allergy-card-a')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('allergy-name')), 'Penicillin');
      await t.tap(find.byKey(const Key('allergy-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(source.saved.single['name'], 'Penicillin');
      expect(source.saved.single['id'], 'a');
    });

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: list and sheet fit', (t) async {
          await open(
            t,
            [
              record('a', 'Aspirin and a rather long allergen name here'),
              record('b', 'Peanuts'),
            ],
            locale: Locale(code),
            screen: Size(width, 900),
          );
          expect(t.takeException(), isNull);
          await t.tap(find.byKey(const Key('allergy-card-a')));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final l10n = AppLocalizations.of(
            t.element(find.byKey(const Key('allergy-name'))),
          );
          expect(find.text(l10n.allergySheetNote), findsOneWidget);
        });
      }
    }
  });
}

/// Something with `toDate()`, like Firestore's Timestamp.
class _Stamp {
  _Stamp(this._date);
  final DateTime _date;
  DateTime toDate() => _date;
}
