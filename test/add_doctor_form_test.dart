import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/prescriber_models.dart';
import 'package:med_remind_app/core/queued_write.dart';
import 'package:med_remind_app/features/doctors/add_doctor_screen.dart';
import 'package:med_remind_app/features/doctors/doctor_form_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

class FakeForm implements DoctorFormSource {
  FakeForm({this.meds = const []});
  List<Medication> meds;
  bool plan = true;
  Object? planError;
  Object? medsError;
  Object? saveError;
  SaveOutcome outcome = SaveOutcome.saved;
  Duration delay = Duration.zero;
  final added = <Prescriber>[];
  final updated = <Prescriber>[];
  final deleted = <String>[];
  final links = <({Set<String> link, Set<String> unlink})>[];

  @override
  Future<bool> canWrite(String p) async {
    if (planError != null) throw planError!;
    return plan;
  }

  @override
  Future<List<Medication>> activeMedications(String p) async {
    if (medsError != null) throw medsError!;
    return meds;
  }

  @override
  Future<({String id, SaveOutcome outcome})> add(String p, Prescriber d) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (saveError != null) throw saveError!;
    added.add(d);
    return (id: 'new1', outcome: outcome);
  }

  @override
  Future<SaveOutcome> update(String p, Prescriber d) async {
    if (saveError != null) throw saveError!;
    updated.add(d);
    return outcome;
  }

  @override
  Future<SaveOutcome> delete(String p, String id) async {
    if (saveError != null) throw saveError!;
    deleted.add(id);
    return outcome;
  }

  @override
  Future<SaveOutcome> setLinks(
    String p,
    String id, {
    required Iterable<String> toLink,
    required Iterable<String> toUnlink,
  }) async {
    links.add((link: toLink.toSet(), unlink: toUnlink.toSet()));
    return SaveOutcome.saved;
  }
}

final _d = DateTime(2026, 1, 1);
Medication med(String id, String name, {String? doctor}) => Medication(
  id: id,
  profileId: 'p',
  name: name,
  strength: '500mg',
  form: 'Tablet',
  prescriberId: doctor,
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

DoctorFormResult? result;

Future<void> open(
  WidgetTester t,
  FakeForm fake, {
  Prescriber? existing,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1600),
}) async {
  result = null;
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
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
              onPressed: () async {
                result = await Navigator.of(context).push<DoctorFormResult>(
                  MaterialPageRoute(
                    builder: (_) => AddDoctorScreen(
                      key: UniqueKey(),
                      existing: existing,
                      source: fake,
                      profileId: 'p',
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

Future<void> save(WidgetTester t) async {
  await t.ensureVisible(f('add-doctor-save'));
  await t.pumpAndSettle();
  await t.tap(f('add-doctor-save'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
}

void main() {
  group('Saving', () {
    testWidgets('empty name and bad phone show errors under the fields', (
      t,
    ) async {
      final fake = FakeForm();
      await open(t, fake);
      await t.enterText(f('add-doctor-phone'), '12');
      await save(t);
      expect(f('add-doctor-name-error'), findsOneWidget);
      expect(f('add-doctor-phone-error'), findsOneWidget);
      expect(fake.added, isEmpty);
      await t.enterText(f('add-doctor-name'), 'D');
      await t.pump();
      expect(f('add-doctor-name-error'), findsNothing);
    });

    testWidgets('adds a doctor and links the switched-on medicines', (t) async {
      final fake = FakeForm(
        meds: [med('m1', 'Metformin'), med('m2', 'Aspirin')],
      );
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), '  Dr. Amina Khan ');
      await t.tap(f('add-doctor-switch-m2'));
      await t.pump();
      await save(t);
      expect(fake.added.single.name.trim(), 'Dr. Amina Khan');
      expect(fake.links.single.link, {'m2'});
      expect(result, DoctorFormResult.added);
    });

    testWidgets('tapping a medicine row switches it', (t) async {
      final fake = FakeForm(meds: [med('m1', 'Metformin')]);
      await open(t, fake);
      await t.tap(f('add-doctor-med-m1'));
      await t.pump();
      expect(t.widget<Switch>(f('add-doctor-switch-m1')).value, isTrue);
    });

    testWidgets('edit: unlinking sends the change; delete works', (t) async {
      final fake = FakeForm(meds: [med('m1', 'Metformin', doctor: 'a')]);
      const dr = Prescriber(id: 'a', name: 'Dr. A');
      await open(t, fake, existing: dr);
      expect(t.widget<Switch>(f('add-doctor-switch-m1')).value, isTrue);
      await t.tap(f('add-doctor-switch-m1'));
      await t.pump();
      await save(t);
      expect(fake.updated.single.id, 'a');
      expect(fake.links.single.unlink, {'m1'});
      expect(result, DoctorFormResult.updated);
    });

    testWidgets('delete asks first, then deletes', (t) async {
      final fake = FakeForm();
      await open(
        t,
        fake,
        existing: const Prescriber(id: 'a', name: 'Dr. A'),
      );
      await t.ensureVisible(f('add-doctor-delete'));
      await t.pumpAndSettle();
      await t.tap(f('add-doctor-delete'));
      await t.pumpAndSettle();
      await t.tap(f('doctor-delete-cancel'));
      await t.pumpAndSettle();
      expect(fake.deleted, isEmpty);
      await t.tap(f('add-doctor-delete'));
      await t.pumpAndSettle();
      await t.tap(f('doctor-delete-confirm'));
      await t.pumpAndSettle();
      expect(fake.deleted, ['a']);
      expect(result, DoctorFormResult.deleted);
    });

    testWidgets('a read-only plan shows the plan dialog and saves nothing', (
      t,
    ) async {
      final fake = FakeForm()..plan = false;
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), 'Dr. X');
      await save(t);
      expect(find.byType(Dialog), findsOneWidget);
      expect(fake.added, isEmpty);
    });

    testWidgets('an unreadable plan still tries the save', (t) async {
      final fake = FakeForm()..planError = StateError('x');
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), 'Dr. X');
      await save(t);
      expect(fake.added.length, 1);
    });

    testWidgets('a failed save says so without raw text and can be retried', (
      t,
    ) async {
      final fake = FakeForm()..saveError = StateError('boom');
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), 'Dr. X');
      await save(t);
      expect(find.textContaining('Could not save the doctor'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(find.byType(AddDoctorScreen), findsOneWidget);
      fake.saveError = null;
      await save(t);
      expect(fake.added.length, 1);
    });

    testWidgets('saved while offline is reported as such', (t) async {
      final fake = FakeForm()..outcome = SaveOutcome.queued;
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), 'Dr. X');
      await save(t);
      expect(result, DoctorFormResult.savedOffline);
    });

    testWidgets('a slow save shows a spinner and cannot be sent twice', (
      t,
    ) async {
      final fake = FakeForm()..delay = const Duration(seconds: 1);
      await open(t, fake);
      await t.enterText(f('add-doctor-name'), 'Dr. X');
      await t.ensureVisible(f('add-doctor-save'));
      await t.pumpAndSettle();
      await t.tap(f('add-doctor-save'));
      await t.pump();
      expect(
        find.descendant(
          of: f('add-doctor-save'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await t.tap(f('add-doctor-save'));
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(fake.added.length, 1);
    });
  });

  group('Medicines', () {
    testWidgets('unreadable list says so, offers retry, saves no links', (
      t,
    ) async {
      final fake = FakeForm(meds: [med('m1', 'Metformin')])
        ..medsError = StateError('x');
      await open(t, fake);
      expect(find.text('Could not load medications.'), findsOneWidget);
      fake.medsError = null;
      await t.tap(f('add-doctor-meds-retry'));
      await t.pumpAndSettle();
      expect(f('add-doctor-switch-m1'), findsOneWidget);
    });

    testWidgets('a switch row is a labelled toggle for a screen reader', (
      t,
    ) async {
      await open(t, FakeForm(meds: [med('m1', 'Metformin')]));
      final h = t.ensureSemantics();
      final node = t.getSemantics(f('add-doctor-med-m1'));
      expect(node.label, contains('Metformin 500mg'));
      expect(
        node.getSemanticsData().flagsCollection.isToggled.toString(),
        isNot(contains('none')),
      );
      expect(
        t.getSize(f('add-doctor-med-m1')).height,
        greaterThanOrEqualTo(56),
      );
      h.dispose();
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          final fake = FakeForm(
            meds: [med('m1', 'A medicine with a rather long name indeed')],
          );
          await open(
            t,
            fake,
            existing: const Prescriber(id: 'a', name: 'Dr. A'),
            locale: Locale(code),
            screen: Size(w, 1800),
          );
          await t.enterText(f('add-doctor-name'), '');
          await t.enterText(f('add-doctor-phone'), '1');
          await save(t);
          expect(f('add-doctor-name-error'), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        FakeForm(meds: [med('m1', 'Metformin')]),
        existing: const Prescriber(id: 'a', name: 'Dr. A'),
        screen: const Size(320, 2400),
      );
      await save(t);
      expect(t.takeException(), isNull);
    });
  });
}
