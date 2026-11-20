import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/core/vitals/symptom_entry.dart';
import 'package:med_remind_app/features/meds/add_symptom_screen.dart';
import 'package:med_remind_app/features/meds/add_symptom_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAddSymptom implements AddSymptomSource {
  FakeAddSymptom({this.meds = const []});

  final List<Medication> meds;
  final saved = <String>[];
  final entries = <SymptomEntry>[];
  Object? saveError;
  Object? medsError;

  @override
  Future<List<Medication>> activeMedications(String profileId) async {
    if (medsError != null) throw medsError!;
    return meds;
  }

  @override
  Future<void> add(String profileId, SymptomEntry entry) async {
    if (saveError != null) throw saveError!;
    saved.add(profileId);
    entries.add(entry);
  }
}

final _date = DateTime(2026, 1, 1);

Medication med(String id, String name) => Medication(
  id: id,
  profileId: 'p',
  name: name,
  strength: '500mg',
  form: 'Tablet',
  schedule: Schedule(
    type: ScheduleType.daily,
    times: const ['08:00'],
    startDate: _date,
  ),
  createdAt: _date,
  createdBy: 'u',
  updatedAt: _date,
  updatedBy: 'u',
);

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
      home: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => screen),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

Future<void> saveIt(WidgetTester t) async {
  await t.ensureVisible(find.text('Save Symptom'));
  await t.tap(find.text('Save Symptom'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('starts empty: no symptom is pre-filled', (t) async {
    await show(t, AddSymptomScreen(source: FakeAddSymptom(), profileId: 'p'));
    final field = t.widget<TextField>(find.byType(TextField).first);
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('saving with no name saves nothing', (t) async {
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await saveIt(t);
    expect(src.entries, isEmpty);
    expect(find.text('Please enter a symptom name.'), findsOneWidget);
  });

  testWidgets('a suggestion chip fills the name', (t) async {
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await t.tap(find.text('Headache'));
    await t.pump();
    await saveIt(t);
    expect(src.entries.single.symptom, 'Headache');
  });

  testWidgets('saves for the given profile with severity and note', (t) async {
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src, profileId: 'p7'));
    await t.enterText(find.byType(TextField).first, 'Rash');
    await t.enterText(find.byType(TextField).last, 'after lunch');
    await t.pump();
    await saveIt(t);
    expect(src.saved, ['p7']);
    expect(src.entries.single.symptom, 'Rash');
    expect(src.entries.single.severity, 3);
    expect(src.entries.single.notes, 'after lunch');
    expect(src.entries.single.medicationId, isNull);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('the selected profile is used when none is given', (t) async {
    await ProfileController.instance.selectProfile(
      memberId: 'kid',
      displayName: 'Kid',
    );
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src));
    await t.enterText(find.byType(TextField).first, 'Rash');
    await t.pump();
    await saveIt(t);
    expect(src.saved, ['kid']);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('the symptom can be linked to an active medicine', (t) async {
    final src = FakeAddSymptom(meds: [med('m1', 'Metformin')]);
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await t.ensureVisible(find.text('No medication linked'));
    await t.pumpAndSettle();
    await t.tap(find.text('No medication linked'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'Metformin 500mg'));
    await t.pumpAndSettle();
    await saveIt(t);
    expect(src.entries.single.medicationId, 'm1');
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('medicines that cannot be loaded do not block the form', (
    t,
  ) async {
    final src = FakeAddSymptom()..medsError = const AppException.network('x');
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await saveIt(t);
    expect(src.entries, hasLength(1));
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('a failed save is told and the form stays', (t) async {
    final src = FakeAddSymptom()..saveError = const AppException.network('x');
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await saveIt(t);
    expect(
      find.text(
        'Could not save the symptom. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.byType(AddSymptomScreen), findsOneWidget);
  });

  testWidgets('a permission error says so', (t) async {
    final src = FakeAddSymptom()
      ..saveError = const AppException.permission('denied');
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await saveIt(t);
    expect(
      find.text('You do not have permission to add symptoms for this profile.'),
      findsOneWidget,
    );
  });

  testWidgets('no profile: says so and saves nothing', (t) async {
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src, profileId: ''));
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await saveIt(t);
    expect(src.entries, isEmpty);
    expect(
      find.text('No profile is selected. Please go back and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('no "Synced" claim and no fake "Caregiver log"', (t) async {
    final src = FakeAddSymptom();
    await show(t, AddSymptomScreen(source: src, profileId: 'p'));
    expect(find.textContaining('CAREGIVER'), findsNothing);
    await t.enterText(find.byType(TextField).first, 'Nausea');
    await t.pump();
    await saveIt(t);
    expect(find.text('Synced'), findsNothing);
    await t.pump(const Duration(seconds: 3));
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          await show(
            t,
            AddSymptomScreen(source: FakeAddSymptom(), profileId: 'p'),
            w: size.width,
            h: size.height,
            locale: Locale(code),
          );
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Save Symptom'), findsNothing);
            expect(find.text('Nausea'), findsNothing);
            expect(find.textContaining('Level'), findsNothing);
            expect(find.text('Cancel'), findsNothing);
            expect(find.textContaining('(Optional)'), findsNothing);
          }
        });
      }
    }
  });
}
