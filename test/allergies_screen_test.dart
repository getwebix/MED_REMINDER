import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/meds/add_allergy_screen.dart';
import 'package:med_remind_app/features/meds/allergies_data.dart';
import 'package:med_remind_app/features/meds/allergies_screen.dart';
import 'package:med_remind_app/features/meds/allergies_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAllergies implements AllergiesSource {
  FakeAllergies([Map<String, List<AllergyRecord>>? byProfile])
    : byProfile = byProfile ?? {};

  final Map<String, List<AllergyRecord>> byProfile;
  final watched = <String>[];
  final saved = <Map<String, Object?>>[];
  final removed = <String>[];
  Object? watchError;
  bool never = false;
  Object? saveError;
  Object? removeError;
  int watchCount = 0;

  @override
  Stream<List<AllergyRecord>> watch(String profileId) async* {
    watched.add(profileId);
    watchCount++;
    if (never) {
      await Completer<void>().future;
    }
    if (watchError != null) throw watchError!;
    yield byProfile[profileId] ?? const [];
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
    if (saveError != null) throw saveError!;
    saved.add({
      'profile': profileId,
      'id': id,
      'name': name,
      'category': category,
      'severity': severity,
      'symptoms': symptoms,
    });
  }

  @override
  Future<void> remove({required String profileId, required String id}) async {
    if (removeError != null) throw removeError!;
    removed.add('$profileId|$id');
  }
}

AllergyRecord record(
  String id,
  String name, {
  AllergySeverity severity = AllergySeverity.high,
  String symptoms = 'rash',
}) {
  return AllergyRecord(
    id: id,
    name: name,
    category: AllergyCategory.medication,
    severity: severity,
    symptoms: symptoms,
    addedAt: DateTime(2026, 9, 1),
  );
}

Future<void> show(
  WidgetTester t,
  Widget screen, {
  double w = 390,
  double h = 844,
  Locale? locale,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void noOverflow(WidgetTester t) => expect(t.takeException(), isNull);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AllergyRecord.fromMap', () {
    final now = DateTime(2026, 11, 20);

    test('reads a normal document', () {
      final r = AllergyRecord.fromMap('a', {
        'name': 'Penicillin',
        'category': 'food',
        'severity': 'high',
        'symptoms': 'rash',
        'addedAt': DateTime(2026, 9, 1),
      }, now: () => now);
      expect(r.name, 'Penicillin');
      expect(r.category, AllergyCategory.food);
      expect(r.severity, AllergySeverity.high);
      expect(r.symptoms, 'rash');
      expect(r.addedAt, DateTime(2026, 9, 1));
    });

    test('a damaged document still reads, with safe defaults', () {
      final r = AllergyRecord.fromMap('a', {
        'severity': 'bogus',
        'category': 7,
      }, now: () => now);
      expect(r.name, '');
      expect(r.severity, AllergySeverity.moderate);
      expect(r.category, AllergyCategory.medication);
      expect(r.addedAt, now);
    });

    test('a document just written has no server time yet: uses now', () {
      final r = AllergyRecord.fromMap('a', {
        'name': 'x',
        'addedAt': null,
      }, now: () => now);
      expect(r.addedAt, now);
    });

    test('an ISO date string is read', () {
      final r = AllergyRecord.fromMap('a', {
        'name': 'x',
        'addedAt': '2026-09-01T00:00:00.000',
      }, now: () => now);
      expect(r.addedAt, DateTime(2026, 9, 1));
    });
  });

  group('which profile is shown', () {
    testWidgets('the profile it is given', (t) async {
      final src = FakeAllergies({
        'p1': [record('a', 'Penicillin')],
        'p2': [record('b', 'Peanuts')],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p2'));
      expect(src.watched, ['p2']);
      expect(find.text('Peanuts'), findsOneWidget);
      expect(find.text('Penicillin'), findsNothing);
    });

    testWidgets('the SELECTED profile when none is given', (t) async {
      await ProfileController.instance.selectProfile(
        memberId: 'kid',
        displayName: 'Kid',
      );
      final src = FakeAllergies({
        'kid': [record('a', 'Latex')],
      });
      await show(t, AllergiesScreen(source: src));
      expect(src.watched, ['kid']);
      expect(find.text('Latex'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('no allergies: says so, count is 0', (t) async {
      await show(t, AllergiesScreen(source: FakeAllergies(), profileId: 'p'));
      expect(find.text('No allergies on file'), findsOneWidget);
      expect(find.text('0 allergies on file'), findsOneWidget);
    });

    testWidgets('the count follows the list', (t) async {
      final src = FakeAllergies({
        'p': [record('a', 'Penicillin'), record('b', 'Peanuts')],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.text('2 allergies on file'), findsOneWidget);
    });

    testWidgets('a failure shows a calm message with Try again, not Error:', (
      t,
    ) async {
      final src = FakeAllergies()
        ..watchError = const AppException.network('offline');
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.textContaining('Error:'), findsNothing);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('Try again reads the list again', (t) async {
      final src = FakeAllergies({
        'p': [record('a', 'Penicillin')],
      })..watchError = const AppException.network('offline');
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      src.watchError = null;
      await t.tap(find.text('Try again'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Penicillin'), findsOneWidget);
      expect(src.watchCount, 2);
    });

    testWidgets('no profile at all: Try again, no crash', (t) async {
      final src = FakeAllergies();
      await show(t, AllergiesScreen(source: src, profileId: ''));
      expect(src.watched, isEmpty);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('text and states', () {
    testWidgets('while loading: skeleton, not a spinner', (t) async {
      final src = FakeAllergies()..never = true;
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('English wording of a card', (t) async {
      final src = FakeAllergies({
        'p': [record('a', 'Penicillin', symptoms: 'rash, swelling')],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.text('Severity: High — rash, swelling'), findsOneWidget);
      expect(find.text('HIGH'), findsOneWidget);
      expect(find.text('Added Sep 1, 2026'), findsOneWidget);
    });

    testWidgets('no symptoms: just the severity', (t) async {
      final src = FakeAllergies({
        'p': [
          record('a', 'Latex', severity: AllergySeverity.mild, symptoms: ''),
        ],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.text('Severity: Mild'), findsOneWidget);
    });

    testWidgets('one allergy: singular', (t) async {
      final src = FakeAllergies({
        'p': [record('a', 'Latex')],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      expect(find.text('1 allergy on file'), findsOneWidget);
    });

    testWidgets('no false promise about checking new medications', (t) async {
      await show(t, AllergiesScreen(source: FakeAllergies(), profileId: 'p'));
      expect(find.textContaining('automatically'), findsNothing);
      expect(find.textContaining('encrypted'), findsNothing);
    });

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: translated, no English left', (t) async {
        final src = FakeAllergies({
          'p': [record('a', 'Penicillin', symptoms: 'rash')],
        });
        await show(
          t,
          AllergiesScreen(source: src, profileId: 'p'),
          locale: Locale(code),
        );
        expect(find.text('Add New Allergy'), findsNothing);
        expect(find.text('Tap an allergy to edit or remove it'), findsNothing);
        expect(find.textContaining('on file'), findsNothing);
        expect(find.textContaining('Severity'), findsNothing);
        expect(find.textContaining('Added'), findsNothing);
        expect(find.text('HIGH'), findsNothing);
      });
    }

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets(
          '$code at ${size.width.toInt()}x${size.height.toInt()}: no overflow, sheet too',
          (t) async {
            final src = FakeAllergies({
              'p': [
                record(
                  'a',
                  'Penicillin',
                  symptoms: 'rash, swelling, trouble breathing',
                ),
              ],
            });
            await show(
              t,
              AllergiesScreen(source: src, profileId: 'p'),
              w: size.width,
              h: size.height,
              locale: Locale(code),
            );
            noOverflow(t);
            await t.tap(find.text('Penicillin'));
            await t.pumpAndSettle();
            noOverflow(t);
          },
        );
      }
    }
  });

  group('edit and remove go to the source', () {
    Future<FakeAllergies> open(WidgetTester t) async {
      final src = FakeAllergies({
        'p': [record('a1', 'Penicillin')],
      });
      await show(t, AllergiesScreen(source: src, profileId: 'p'));
      await t.tap(find.text('Penicillin'));
      await t.pumpAndSettle();
      return src;
    }

    testWidgets('Save Changes saves THIS allergy for THIS profile', (t) async {
      final src = await open(t);
      await t.enterText(
        find.widgetWithText(TextField, 'Penicillin'),
        'Amoxicillin',
      );
      await t.tap(find.text('Save Changes'));
      await t.pumpAndSettle();
      expect(src.saved, hasLength(1));
      expect(src.saved.single['profile'], 'p');
      expect(src.saved.single['id'], 'a1');
      expect(src.saved.single['name'], 'Amoxicillin');
      expect(find.text('Save Changes'), findsNothing);
    });

    testWidgets('an empty name is refused before anything is saved', (t) async {
      final src = await open(t);
      await t.enterText(find.widgetWithText(TextField, 'Penicillin'), '  ');
      await t.tap(find.text('Save Changes'));
      await t.pumpAndSettle();
      expect(src.saved, isEmpty);
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('a failed save keeps the sheet open and says why', (t) async {
      final src = await open(t);
      src.saveError = const AppException.permission('denied');
      await t.tap(find.text('Save Changes'));
      await t.pumpAndSettle();
      expect(find.text('Save Changes'), findsOneWidget);
      expect(
        find.text(
          'You do not have access to this. If something changed, go back and sign in again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Remove asks first', (t) async {
      final src = await open(t);
      await t.tap(find.text('Remove this allergy'));
      await t.pumpAndSettle();
      expect(find.text('Remove Penicillin?'), findsOneWidget);
      expect(src.removed, isEmpty);
    });

    testWidgets('Cancel removes nothing', (t) async {
      final src = await open(t);
      await t.tap(find.text('Remove this allergy'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('allergy-remove-cancel')));
      await t.pumpAndSettle();
      expect(src.removed, isEmpty);
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('confirming removes it from this profile', (t) async {
      final src = await open(t);
      await t.tap(find.text('Remove this allergy'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('allergy-remove-confirm')));
      await t.pumpAndSettle();
      expect(src.removed, ['p|a1']);
      expect(find.text('Save Changes'), findsNothing);
    });

    testWidgets('a failed removal keeps the sheet and says why', (t) async {
      final src = await open(t);
      src.removeError = const AppException.permission('denied');
      await t.tap(find.text('Remove this allergy'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('allergy-remove-confirm')));
      await t.pumpAndSettle();
      expect(find.text('Save Changes'), findsOneWidget);
      expect(
        find.text(
          'You do not have access to this. If something changed, go back and sign in again.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Add Allergy', () {
    Future<FakeAllergies> openAdd(
      WidgetTester t, {
      Locale? locale,
      double w = 390,
      double h = 844,
    }) async {
      final src = FakeAllergies();
      await show(
        t,
        AddAllergyScreen(source: src, profileId: 'p9'),
        locale: locale,
        w: w,
        h: h,
      );
      return src;
    }

    Future<void> saveIt(WidgetTester t) async {
      await t.ensureVisible(find.text('Save allergy'));
      await t.tap(find.text('Save allergy'));
      await t.pumpAndSettle();
    }

    testWidgets('saves for the given profile through the source', (t) async {
      final src = await openAdd(t);
      await t.enterText(find.byType(TextField).first, 'Latex');
      await t.pump();
      await saveIt(t);
      expect(src.saved, hasLength(1));
      expect(src.saved.single['profile'], 'p9');
      expect(src.saved.single['id'], isNull);
      expect(src.saved.single['name'], 'Latex');
      expect(src.saved.single['severity'], AllergySeverity.high);
      expect(src.saved.single['category'], AllergyCategory.medication);
    });

    testWidgets('the chosen type and severity are what is saved', (t) async {
      final src = await openAdd(t);
      await t.enterText(find.byType(TextField).first, 'Peanuts');
      await t.ensureVisible(find.byKey(const Key('allergy-type-food')));
      await t.tap(find.byKey(const Key('allergy-type-food')));
      await t.pump();
      await t.tap(find.text('Mild'));
      await t.pump();
      await saveIt(t);
      expect(src.saved.single['category'], AllergyCategory.food);
      expect(src.saved.single['severity'], AllergySeverity.mild);
    });

    testWidgets('an empty name saves nothing', (t) async {
      final src = await openAdd(t);
      await saveIt(t);
      expect(src.saved, isEmpty);
    });

    testWidgets('a name longer than 100 characters is cut', (t) async {
      final src = await openAdd(t);
      await t.enterText(find.byType(TextField).first, 'a' * 150);
      await t.pump();
      await saveIt(t);
      expect((src.saved.single['name'] as String).length, 100);
    });

    testWidgets('a failed save is told and the screen stays', (t) async {
      final src = await openAdd(t);
      src.saveError = const AppException.network('offline');
      await t.enterText(find.byType(TextField).first, 'Latex');
      await t.pump();
      await saveIt(t);
      expect(find.byType(AddAllergyScreen), findsOneWidget);
    });

    testWidgets('no false promises and no filler', (t) async {
      await openAdd(t);
      expect(find.textContaining('HIPAA'), findsNothing);
      expect(find.textContaining('Automated'), findsNothing);
      expect(find.textContaining('scans'), findsNothing);
      expect(find.text('Step 1 of 1'), findsNothing);
      expect(find.textContaining('when you open it'), findsOneWidget);
    });

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}: '
            'no overflow', (t) async {
          await openAdd(t, locale: Locale(code), w: size.width, h: size.height);
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Save allergy'), findsNothing);
            expect(find.text('Cancel'), findsNothing);
            expect(find.textContaining('Optional'), findsNothing);
            expect(find.textContaining('SEVERITY'), findsNothing);
            expect(find.text('Food'), findsNothing);
          }
        });
      }
    }
  });
}
