import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/add_allergy_screen.dart';
import 'package:med_remind_app/features/meds/allergies_data.dart';
import 'package:med_remind_app/features/meds/allergies_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

AllergyRecord record(String name) => AllergyRecord(
  id: name,
  name: name,
  category: AllergyCategory.medication,
  severity: AllergySeverity.high,
  symptoms: '',
  addedAt: DateTime(2026, 11, 1),
);

class FakeAllergies implements AllergiesSource {
  FakeAllergies([this.records = const []]);

  final List<AllergyRecord> records;
  Object? watchError;
  Duration saveDelay = Duration.zero;
  final saved = <Map<String, Object?>>[];

  @override
  Stream<List<AllergyRecord>> watch(String profileId) async* {
    if (watchError != null) throw watchError!;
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
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    saved.add({
      'profileId': profileId,
      'name': name,
      'category': category,
      'severity': severity,
      'symptoms': symptoms,
    });
  }

  @override
  Future<void> remove({required String profileId, required String id}) async {}
}

Future<void> open(
  WidgetTester t,
  FakeAllergies source, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1200),
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AddAllergyScreen(key: UniqueKey(), source: source, profileId: 'p9'),
    ),
  );
  await t.pump();
}

Finder f(String key) => find.byKey(Key(key));

Future<void> save(WidgetTester t) async {
  final b = f('add-allergy-save');
  await t.ensureVisible(b);
  await t.pumpAndSettle();
  await t.tap(b);
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  group('Saving', () {
    testWidgets('an empty name shows the error under the field', (t) async {
      final src = FakeAllergies();
      await open(t, src);
      await save(t);
      expect(f('add-allergy-name-error'), findsOneWidget);
      expect(src.saved, isEmpty);
      await t.enterText(f('add-allergy-name'), 'L');
      await t.pump();
      expect(f('add-allergy-name-error'), findsNothing);
    });

    testWidgets('extra spaces in the name are cleaned', (t) async {
      final src = FakeAllergies();
      await open(t, src);
      await t.enterText(f('add-allergy-name'), '  Peanut   butter ');
      await save(t);
      expect(src.saved.single['name'], 'Peanut butter');
    });

    testWidgets('the chosen severity and type are saved', (t) async {
      final src = FakeAllergies();
      await open(t, src);
      await t.enterText(f('add-allergy-name'), 'Peanuts');
      await t.tap(f('add-allergy-severity-mild'));
      await t.tap(f('allergy-type-food'));
      await t.pump();
      await save(t);
      expect(src.saved.single['severity'], AllergySeverity.mild);
      expect(src.saved.single['category'], AllergyCategory.food);
    });

    testWidgets(
      'while saving: a spinner, and a second tap saves nothing more',
      (t) async {
        final src = FakeAllergies()..saveDelay = const Duration(seconds: 1);
        await open(t, src);
        await t.enterText(f('add-allergy-name'), 'Latex');
        final b = f('add-allergy-save');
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
        expect(src.saved.length, 1);
      },
    );
  });

  group('The same allergy twice', () {
    testWidgets('the same name, whatever the case or spaces, is refused', (
      t,
    ) async {
      final src = FakeAllergies([record('Penicillin')]);
      await open(t, src);
      await t.enterText(f('add-allergy-name'), '  penicillin ');
      await save(t);
      expect(src.saved, isEmpty);
      expect(
        find.text('penicillin is already on your allergy list.'),
        findsOneWidget,
      );
      expect(find.byType(AddAllergyScreen), findsOneWidget);
    });

    testWidgets('the same medicine with a strength is the same allergy', (
      t,
    ) async {
      final src = FakeAllergies([record('Aspirin')]);
      await open(t, src);
      await t.enterText(f('add-allergy-name'), 'Aspirin 81 MG Oral Tablet');
      await save(t);
      expect(src.saved, isEmpty);
    });

    testWidgets('a different allergy is saved', (t) async {
      final src = FakeAllergies([record('Penicillin')]);
      await open(t, src);
      await t.enterText(f('add-allergy-name'), 'Latex');
      await save(t);
      expect(src.saved.single['name'], 'Latex');
    });

    testWidgets('when the list cannot be read, the allergy is still saved', (
      t,
    ) async {
      final src = FakeAllergies()..watchError = StateError('offline');
      await open(t, src);
      await t.enterText(f('add-allergy-name'), 'Latex');
      await save(t);
      expect(src.saved.single['name'], 'Latex');
    });
  });

  group('Suggestions', () {
    testWidgets('medicines are offered, picking one fills the name', (t) async {
      final src = FakeAllergies();
      await open(t, src);
      await t.enterText(f('add-allergy-name'), 'metformin');
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
      await t.pump();
      expect(f('allergy-suggestion-0'), findsOneWidget);
      // Nothing that looks like an automatic choice or a class.
      expect(find.text('Primary match'), findsNothing);
      expect(find.text('Drug class'), findsNothing);

      final picked = t
          .widget<Text>(
            find
                .descendant(
                  of: f('allergy-suggestion-0'),
                  matching: find.byType(Text),
                )
                .first,
          )
          .data!;
      await t.tap(f('allergy-suggestion-0'));
      await t.pump();
      expect(
        t.widget<TextField>(f('add-allergy-name')).controller!.text,
        picked,
      );
      expect(f('allergy-suggestion-0'), findsNothing);
    });
  });

  group('Buttons and words', () {
    testWidgets('named, real buttons', (t) async {
      await open(t, FakeAllergies());
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(f('add-allergy-cancel'), findsOneWidget);
      final handle = t.ensureSemantics();
      final node = t.getSemantics(f('add-allergy-severity-high'));
      expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
      handle.dispose();
    });

    testWidgets('the note says by name, when adding and when opening', (
      t,
    ) async {
      await open(t, FakeAllergies());
      await t.enterText(f('add-allergy-name'), 'Latex');
      await t.pump();
      expect(
        find.text(
          'A medicine is checked against Latex by name, when you add it and when you open it.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(
            t,
            FakeAllergies(),
            locale: Locale(code),
            screen: Size(width, 1400),
          );
          final l10n = AppLocalizations.of(
            t.element(find.byType(AddAllergyScreen)),
          );
          await t.enterText(
            f('add-allergy-name'),
            'A rather long allergen name that goes on and on',
          );
          await t.pump();
          expect(find.text(l10n.addAllergySave), findsOneWidget);
          expect(t.takeException(), isNull);
          // The error under the field fits too.
          await t.enterText(f('add-allergy-name'), '');
          await save(t);
          expect(find.text(l10n.allergySheetNameRequired), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, FakeAllergies(), screen: const Size(320, 1800));
      expect(t.takeException(), isNull);
    });
  });
}
