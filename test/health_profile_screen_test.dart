import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/queued_write.dart';
import 'package:med_remind_app/features/meds/allergies_data.dart';
import 'package:med_remind_app/features/profile/health_profile_screen.dart';
import 'package:med_remind_app/features/profile/health_profile_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeHealth implements HealthProfileSource {
  FakeHealth({this.data});
  HealthProfileData? data;
  Object? loadError;
  Object? saveError;
  SaveOutcome outcome = SaveOutcome.saved;
  int loads = 0;
  final saves =
      <
        ({
          String profile,
          List<String> conditions,
          List<String> add,
          List<String> remove,
        })
      >[];

  @override
  Future<HealthProfileData?> load() async {
    loads++;
    if (loadError != null) throw loadError!;
    return data;
  }

  @override
  Future<SaveOutcome> save({
    required String profileId,
    required List<String> conditions,
    required List<String> addAllergies,
    required List<String> removeAllergyIds,
  }) async {
    if (saveError != null) throw saveError!;
    saves.add((
      profile: profileId,
      conditions: conditions,
      add: addAllergies,
      remove: removeAllergyIds,
    ));
    return outcome;
  }
}

AllergyRecord allergy(String id, String name) => AllergyRecord(
  id: id,
  name: name,
  category: AllergyCategory.medication,
  severity: AllergySeverity.high,
  symptoms: '',
  addedAt: DateTime(2026, 1, 1),
);

HealthProfileData profile({
  List<String> conditions = const [],
  List<AllergyRecord> allergies = const [],
}) => HealthProfileData(
  profileId: 'p',
  conditions: conditions,
  allergies: allergies,
);

int went = 0;

Future<void> open(
  WidgetTester t,
  FakeHealth fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 2000),
}) async {
  went = 0;
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HealthProfileScreen(
        key: UniqueKey(),
        source: fake,
        onContinue: () => went++,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

Future<void> cont(WidgetTester t) async {
  await t.tap(find.text('Continue'));
  await t.pumpAndSettle();
}

void main() {
  group('Loading', () {
    testWidgets('shows what is on file: ticked conditions and allergy chips', (
      t,
    ) async {
      final fake = FakeHealth(
        data: profile(
          conditions: ['Diabetes', 'Arthritis'],
          allergies: [allergy('a1', 'Penicillin')],
        ),
      );
      await open(t, fake);
      expect(find.text('Penicillin'), findsOneWidget);
      // A condition typed earlier is visible and ticked, not hidden.
      expect(f('hp-cond-Arthritis'), findsOneWidget);
      expect(
        find.descendant(
          of: f('hp-cond-Arthritis'),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed load saves nothing and offers retry', (t) async {
      final fake = FakeHealth(data: profile())..loadError = StateError('x');
      await open(t, fake);
      expect(f('hp-load-problem'), findsOneWidget);
      expect(find.textContaining('StateError'), findsNothing);
      await cont(t);
      expect(fake.saves, isEmpty);
      expect(went, 0);
      fake.loadError = null;
      await t.tap(f('hp-retry'));
      await t.pumpAndSettle();
      expect(find.text('Common conditions'.toUpperCase()), findsOneWidget);
    });

    testWidgets('no profile for the account says so and saves nothing', (
      t,
    ) async {
      final fake = FakeHealth();
      await open(t, fake);
      expect(find.textContaining('No profile was found'), findsWidgets);
      await cont(t);
      expect(fake.saves, isEmpty);
    });
  });

  group('Saving', () {
    testWidgets('saves the ticked conditions and goes on', (t) async {
      final fake = FakeHealth(data: profile());
      await open(t, fake);
      await t.tap(f('hp-cond-Diabetes'));
      await t.tap(f('hp-cond-Asthma'));
      await t.pump();
      await cont(t);
      expect(fake.saves.single.conditions.toSet(), {'Diabetes', 'Asthma'});
      expect(went, 1);
    });

    testWidgets('untick removes a condition that was on file', (t) async {
      final fake = FakeHealth(data: profile(conditions: ['Diabetes']));
      await open(t, fake);
      await t.tap(f('hp-cond-Diabetes'));
      await t.pump();
      await cont(t);
      expect(fake.saves.single.conditions, isEmpty);
    });

    testWidgets('a new allergy is added once; one on file is not added again', (
      t,
    ) async {
      final fake = FakeHealth(
        data: profile(allergies: [allergy('a1', 'Penicillin')]),
      );
      await open(t, fake);
      await t.enterText(f('hp-allergy-input'), 'Peanuts');
      await t.tap(f('hp-allergy-add'));
      await t.pump();
      await cont(t);
      expect(fake.saves.single.add, ['Peanuts']);
      expect(fake.saves.single.remove, isEmpty);
    });

    testWidgets('removing an allergy that was on file deletes it', (t) async {
      final fake = FakeHealth(
        data: profile(
          allergies: [allergy('a1', 'Penicillin'), allergy('a2', 'Peanuts')],
        ),
      );
      await open(t, fake);
      await t.tap(f('hp-allergy-remove-Penicillin'));
      await t.pump();
      await cont(t);
      expect(fake.saves.single.remove, ['a1']);
      expect(fake.saves.single.add, isEmpty);
    });

    testWidgets(
      'adding and removing a new one in the same visit saves nothing',
      (t) async {
        final fake = FakeHealth(data: profile());
        await open(t, fake);
        await t.enterText(f('hp-allergy-input'), 'Peanuts');
        await t.tap(f('hp-allergy-add'));
        await t.pump();
        await t.tap(f('hp-allergy-remove-Peanuts'));
        await t.pump();
        await cont(t);
        expect(fake.saves.single.add, isEmpty);
        expect(fake.saves.single.remove, isEmpty);
      },
    );

    testWidgets('a failed save stays on the screen with a clear message', (
      t,
    ) async {
      final fake = FakeHealth(data: profile())..saveError = StateError('boom');
      await open(t, fake);
      await cont(t);
      expect(
        find.textContaining('Could not save your health profile'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
      expect(went, 0);
      fake.saveError = null;
      // The message sits over the button until it goes away.
      await t.pump(const Duration(seconds: 6));
      await t.pumpAndSettle();
      await cont(t);
      expect(went, 1);
    });

    testWidgets('saved offline says so and goes on', (t) async {
      final fake = FakeHealth(data: profile())..outcome = SaveOutcome.queued;
      await open(t, fake);
      await cont(t);
      expect(find.textContaining('Saved on this phone'), findsOneWidget);
      expect(went, 1);
    });

    testWidgets('Skip goes on without saving', (t) async {
      final fake = FakeHealth(data: profile());
      await open(t, fake);
      await t.tap(f('onboarding-skip'));
      await t.pumpAndSettle();
      expect(went, 1);
      expect(fake.saves, isEmpty);
    });
  });

  group('Allergy field', () {
    testWidgets('empty and duplicate show an error under the field', (t) async {
      final fake = FakeHealth(
        data: profile(allergies: [allergy('a1', 'Penicillin')]),
      );
      await open(t, fake);
      await t.tap(f('hp-allergy-add'));
      await t.pump();
      expect(find.text('Type the name of an allergy first.'), findsOneWidget);
      await t.enterText(f('hp-allergy-input'), '  penicillin ');
      await t.tap(f('hp-allergy-add'));
      await t.pump();
      expect(find.textContaining('already in your list'), findsOneWidget);
      await t.enterText(f('hp-allergy-input'), 'x');
      await t.pump();
      expect(f('hp-allergy-error'), findsNothing);
    });

    testWidgets('the remove button has a name and is 44 high', (t) async {
      final fake = FakeHealth(
        data: profile(allergies: [allergy('a1', 'Penicillin')]),
      );
      await open(t, fake);
      expect(find.byTooltip('Remove Penicillin'), findsOneWidget);
      expect(
        t.getSize(f('hp-allergy-remove-Penicillin')).height,
        greaterThanOrEqualTo(44),
      );
      expect(find.byTooltip('Add allergy'), findsOneWidget);
    });
  });

  group('Custom condition', () {
    testWidgets('typed condition becomes a ticked card', (t) async {
      final fake = FakeHealth(data: profile());
      await open(t, fake);
      await t.tap(f('hp-add-condition'));
      await t.pumpAndSettle();
      await t.enterText(f('hp-condition-input'), '  Arthritis ');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(f('hp-cond-Arthritis'), findsOneWidget);
      await cont(t);
      expect(fake.saves.single.conditions, ['Arthritis']);
    });

    testWidgets(
      'empty shows an error; a name that is already a card ticks it',
      (t) async {
        final fake = FakeHealth(data: profile());
        await open(t, fake);
        await t.tap(f('hp-add-condition'));
        await t.pumpAndSettle();
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(find.text('Please type a condition name.'), findsOneWidget);
        await t.enterText(f('hp-condition-input'), 'diabetes');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        await cont(t);
        expect(fake.saves.single.conditions, ['Diabetes']);
      },
    );
  });

  testWidgets('condition cards say whether they are selected', (t) async {
    final fake = FakeHealth(data: profile(conditions: ['Diabetes']));
    await open(t, fake);
    final h = t.ensureSemantics();
    final node = t.getSemantics(f('hp-cond-Diabetes'));
    expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
    expect(t.getSize(f('hp-cond-Diabetes')).height, greaterThanOrEqualTo(44));
    h.dispose();
  });

  testWidgets('the step line and Skip are translated', (t) async {
    await open(t, FakeHealth(data: profile()), locale: const Locale('es'));
    expect(find.text('Paso 1 de 3'), findsOneWidget);
    expect(find.text('Omitir'), findsOneWidget);
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          final fake = FakeHealth(
            data: profile(
              conditions: ['Diabetes', 'A condition with a really long name'],
              allergies: [
                allergy('a1', 'A very long allergy name that keeps going'),
              ],
            ),
          );
          await open(t, fake, locale: Locale(code), screen: Size(w, 2400));
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final fake = FakeHealth(
        data: profile(
          conditions: ['Diabetes'],
          allergies: [allergy('a1', 'Penicillin')],
        ),
      );
      await open(t, fake, screen: const Size(320, 3600));
      expect(t.takeException(), isNull);
    });
  });
}
