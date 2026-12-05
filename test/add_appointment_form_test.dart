import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/appointment_models.dart';
import 'package:med_remind_app/core/doctors/appointment_validator.dart';
import 'package:med_remind_app/core/doctors/prescriber_models.dart';
import 'package:med_remind_app/core/queued_write.dart';
import 'package:med_remind_app/core/services/appointment_reminders.dart';
import 'package:med_remind_app/features/meds/add_appointment_screen.dart';
import 'package:med_remind_app/features/meds/appointment_form_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeForm implements AppointmentFormSource {
  FakeForm({this.doctorList = const []});
  List<Prescriber> doctorList;
  bool plan = true;
  Object? planError;
  Object? doctorsError;
  Object? saveError;
  SaveOutcome outcome = SaveOutcome.saved;
  ReminderStatus reminders = ReminderStatus.set;
  Duration delay = Duration.zero;
  final added = <Appointment>[];
  final updated = <Appointment>[];
  final deleted = <String>[];
  final scheduled = <Appointment>[];
  final cancelled = <Appointment>[];
  String? scheduledDoctor;

  @override
  Future<bool> canWrite(String p) async {
    if (planError != null) throw planError!;
    return plan;
  }

  @override
  Future<List<Prescriber>> doctors(String p) async {
    if (doctorsError != null) throw doctorsError!;
    return doctorList;
  }

  @override
  Future<({Appointment saved, SaveOutcome outcome})> add(
    String p,
    Appointment d,
  ) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (saveError != null) throw saveError!;
    added.add(d);
    return (
      saved: Appointment(
        id: 'new1',
        startsAt: d.startsAt,
        prescriberId: d.prescriberId,
        type: d.type,
        location: d.location,
        notes: d.notes,
        reminderOffsets: d.reminderOffsets,
      ),
      outcome: outcome,
    );
  }

  @override
  Future<SaveOutcome> update(String p, Appointment a) async {
    if (saveError != null) throw saveError!;
    updated.add(a);
    return outcome;
  }

  @override
  Future<SaveOutcome> delete(String p, String id) async {
    if (saveError != null) throw saveError!;
    deleted.add(id);
    return outcome;
  }

  @override
  Future<ReminderStatus> setReminders(
    String p,
    Appointment a, {
    String? doctorName,
  }) async {
    scheduled.add(a);
    scheduledDoctor = doctorName;
    return reminders;
  }

  @override
  Future<void> cancelReminders(Appointment a) async => cancelled.add(a);
}

/// 15 Dec 2026, 10:00.
DateTime now = DateTime(2026, 12, 15, 10);
DateTime clock() => now;

const drA = Prescriber(
  id: 'a',
  name: 'Dr. Amina Khan',
  specialty: 'Cardiology',
);

AppointmentFormOutcome? result;

Future<void> open(
  WidgetTester t,
  FakeForm fake, {
  Appointment? existing,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 2000),
}) async {
  result = null;
  now = DateTime(2026, 12, 15, 10);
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
                result = await Navigator.of(context)
                    .push<AppointmentFormOutcome>(
                      MaterialPageRoute(
                        builder: (_) => AddAppointmentScreen(
                          key: UniqueKey(),
                          existing: existing,
                          source: fake,
                          profileId: 'p',
                          clock: clock,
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
  await t.ensureVisible(f('add-appointment-save'));
  await t.pumpAndSettle();
  await t.tap(f('add-appointment-save'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
}

final future = Appointment(
  id: 'x1',
  startsAt: DateTime(2026, 12, 30, 9),
  prescriberId: 'a',
  type: AppointmentType.labReview,
  reminderOffsets: const [1440, 60],
);
final past = Appointment(id: 'x2', startsAt: DateTime(2026, 12, 1, 9));

void main() {
  group('Saving', () {
    testWidgets(
      'adds with the defaults: a week ahead, first doctor, reminders',
      (t) async {
        final fake = FakeForm(doctorList: [drA]);
        await open(t, fake);
        await save(t);
        final a = fake.added.single;
        expect(a.startsAt, DateTime(2026, 12, 22, 10, 30));
        expect(a.prescriberId, 'a');
        expect(fake.scheduled.single.id, 'new1');
        expect(fake.scheduledDoctor, 'Dr. Amina Khan');
        expect(result!.result, AppointmentFormResult.added);
        expect(result!.reminders, ReminderStatus.set);
      },
    );

    testWidgets('type and reminder chips change what is saved', (t) async {
      final fake = FakeForm();
      await open(t, fake);
      await t.tap(f('add-appointment-type-checkup'));
      await t.tap(f('add-appointment-offset-1440'));
      await t.pump();
      await save(t);
      final a = fake.added.single;
      expect(a.type, AppointmentType.checkup);
      expect(a.reminderOffsets.contains(1440), isFalse);
    });

    testWidgets('chips say they are selected and are at least 44 high', (
      t,
    ) async {
      await open(t, FakeForm());
      final h = t.ensureSemantics();
      final node = t.getSemantics(f('add-appointment-type-follow_up'));
      expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
      expect(
        t.getSize(f('add-appointment-offset-30')).height,
        greaterThanOrEqualTo(44),
      );
      h.dispose();
    });

    testWidgets('a time that has passed is an error under the row', (t) async {
      final fake = FakeForm();
      await open(t, fake);
      // The time passes while the form is open: the default (22 Dec) is now
      // behind the clock.
      now = DateTime(2026, 12, 23, 10);
      await save(t);
      expect(f('add-appointment-when-error'), findsOneWidget);
      expect(fake.added, isEmpty);
    });

    testWidgets('editing a past appointment is allowed', (t) async {
      final fake = FakeForm();
      await open(t, fake, existing: past);
      await save(t);
      expect(fake.updated.single.id, 'x2');
      expect(result!.result, AppointmentFormResult.updated);
    });

    testWidgets('edit keeps the doctor and reminders it had', (t) async {
      final fake = FakeForm(doctorList: [drA]);
      await open(t, fake, existing: future);
      await save(t);
      final a = fake.updated.single;
      expect(a.prescriberId, 'a');
      expect(a.reminderOffsets, [1440, 60]);
    });

    testWidgets('the doctor can be changed to none', (t) async {
      final fake = FakeForm(doctorList: [drA]);
      await open(t, fake, existing: future);
      await t.tap(f('add-appointment-doctor'));
      await t.pumpAndSettle();
      await t.tap(find.text('No doctor'));
      await t.pumpAndSettle();
      await save(t);
      expect(fake.updated.single.prescriberId, isNull);
    });

    testWidgets('a read-only plan shows the plan dialog and saves nothing', (
      t,
    ) async {
      final fake = FakeForm()..plan = false;
      await open(t, fake);
      await save(t);
      expect(find.byType(Dialog), findsOneWidget);
      expect(fake.added, isEmpty);
    });

    testWidgets('an unreadable plan still tries the save', (t) async {
      final fake = FakeForm()..planError = StateError('x');
      await open(t, fake);
      await save(t);
      expect(fake.added.length, 1);
    });

    testWidgets('a failed save says so without raw text and can be retried', (
      t,
    ) async {
      final fake = FakeForm()..saveError = StateError('boom');
      await open(t, fake);
      await save(t);
      expect(
        find.textContaining('Could not save the appointment'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
      expect(fake.scheduled, isEmpty);
      fake.saveError = null;
      await save(t);
      expect(fake.added.length, 1);
    });

    testWidgets('offline is reported to the list', (t) async {
      final fake = FakeForm()..outcome = SaveOutcome.queued;
      await open(t, fake);
      await save(t);
      expect(result!.savedOffline, isTrue);
    });

    testWidgets('a reminder that could not be set is reported, not hidden', (
      t,
    ) async {
      final fake = FakeForm()..reminders = ReminderStatus.notificationsOff;
      await open(t, fake);
      await save(t);
      expect(result!.reminders, ReminderStatus.notificationsOff);
      expect(fake.added.length, 1);
    });

    testWidgets('a slow save shows a spinner and cannot be sent twice', (
      t,
    ) async {
      final fake = FakeForm()..delay = const Duration(seconds: 1);
      await open(t, fake);
      await t.ensureVisible(f('add-appointment-save'));
      await t.pumpAndSettle();
      await t.tap(f('add-appointment-save'));
      await t.pump();
      expect(
        find.descendant(
          of: f('add-appointment-save'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await t.tap(f('add-appointment-save'));
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(fake.added.length, 1);
    });
  });

  group('Delete', () {
    testWidgets('asks first, then deletes and cancels the reminders', (
      t,
    ) async {
      final fake = FakeForm();
      await open(t, fake, existing: future);
      await t.ensureVisible(f('add-appointment-delete'));
      await t.pumpAndSettle();
      await t.tap(f('add-appointment-delete'));
      await t.pumpAndSettle();
      await t.tap(f('appointment-delete-cancel'));
      await t.pumpAndSettle();
      expect(fake.deleted, isEmpty);
      await t.tap(f('add-appointment-delete'));
      await t.pumpAndSettle();
      await t.tap(f('appointment-delete-confirm'));
      await t.pumpAndSettle();
      expect(fake.deleted, ['x1']);
      expect(fake.cancelled.single.id, 'x1');
      expect(result!.result, AppointmentFormResult.deleted);
    });

    testWidgets('a failed delete keeps the reminders', (t) async {
      final fake = FakeForm()..saveError = StateError('x');
      await open(t, fake, existing: future);
      await t.ensureVisible(f('add-appointment-delete'));
      await t.pumpAndSettle();
      await t.tap(f('add-appointment-delete'));
      await t.pumpAndSettle();
      await t.tap(f('appointment-delete-confirm'));
      await t.pumpAndSettle();
      expect(fake.cancelled, isEmpty);
      expect(find.textContaining('Could not delete'), findsOneWidget);
    });
  });

  group('Doctors', () {
    testWidgets('an unreadable doctor list says so in the picker', (t) async {
      final fake = FakeForm()..doctorsError = StateError('x');
      await open(t, fake);
      await t.tap(f('add-appointment-doctor'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not load doctors'), findsOneWidget);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            FakeForm(
              doctorList: [
                const Prescriber(
                  id: 'a',
                  name: 'Dr. A very long doctor name that keeps going',
                  specialty: 'A long specialty name here',
                ),
              ],
            ),
            existing: future,
            locale: Locale(code),
            screen: Size(w, 2200),
          );
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        FakeForm(doctorList: [drA]),
        existing: future,
        screen: const Size(320, 3200),
      );
      expect(t.takeException(), isNull);
    });
  });
}
