import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:med_remind_app/core/doctors/appointment_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/appointment_models.dart';
import 'package:med_remind_app/features/meds/appointment_screen.dart';
import 'package:med_remind_app/features/meds/appointments_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeAppointments implements AppointmentsSource {
  FakeAppointments(this.snapshot);
  AppointmentsSnapshot snapshot;
  Object? error;
  int loads = 0;

  @override
  Future<AppointmentsSnapshot> load(String profileId, {DateTime? now}) async {
    loads++;
    if (error != null) throw error!;
    return snapshot;
  }
}

/// 15 Dec 2026, 10:00.
DateTime clock() => DateTime(2026, 12, 15, 10);

Appointment appt(
  String id,
  DateTime at, {
  String? doctor,
  AppointmentType type = AppointmentType.checkup,
}) => Appointment(id: id, startsAt: at, prescriberId: doctor, type: type);

final soon = appt('a1', DateTime(2026, 12, 20, 9), doctor: 'd1');
final later = appt(
  'a2',
  DateTime(2027, 1, 5, 14),
  type: AppointmentType.labReview,
);
final old1 = appt('p1', DateTime(2026, 11, 1, 9));
final old2 = appt('p2', DateTime(2026, 12, 1, 9));

Future<void> open(
  WidgetTester t,
  FakeAppointments fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1600),
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppointmentsScreen(
        key: UniqueKey(),
        source: fake,
        profileId: 'p',
        clock: clock,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

AppointmentsSnapshot snap({
  List<Appointment>? list,
  Map<String, String>? names = const {'d1': 'Dr. Khan'},
  int? doctors = 1,
  int? notes = 2,
  bool canWrite = true,
}) => AppointmentsSnapshot(
  appointments: list ?? [later, old1, soon, old2],
  doctorNames: names,
  doctorCount: doctors,
  openNotes: notes,
  canWrite: canWrite,
);

void main() {
  testWidgets('upcoming first, soonest on top, with the doctor name', (
    t,
  ) async {
    await open(t, FakeAppointments(snap()));
    expect(f('appointment-card-a1'), findsOneWidget);
    expect(f('appointment-card-a2'), findsOneWidget);
    expect(f('appointment-card-p1'), findsNothing);
    expect(
      t.getTopLeft(f('appointment-card-a1')).dy,
      lessThan(t.getTopLeft(f('appointment-card-a2')).dy),
    );
    expect(find.text('Dr. Khan'), findsOneWidget);
  });

  testWidgets('past tab shows the newest first', (t) async {
    await open(t, FakeAppointments(snap()));
    await t.tap(f('appointments-tab-past'));
    await t.pumpAndSettle();
    expect(f('appointment-card-a1'), findsNothing);
    expect(
      t.getTopLeft(f('appointment-card-p2')).dy,
      lessThan(t.getTopLeft(f('appointment-card-p1')).dy),
    );
  });

  testWidgets('the tabs say which one is selected', (t) async {
    await open(t, FakeAppointments(snap()));
    final h = t.ensureSemantics();
    final node = t.getSemantics(f('appointments-tab-upcoming'));
    expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
    expect(
      t.getSize(f('appointments-tab-past')).height,
      greaterThanOrEqualTo(44),
    );
    h.dispose();
  });

  testWidgets('empty tabs say so', (t) async {
    await open(t, FakeAppointments(snap(list: [old1])));
    expect(find.text('No upcoming appointments'), findsOneWidget);
    await t.tap(f('appointments-tab-past'));
    await t.pumpAndSettle();
    expect(f('appointment-card-p1'), findsOneWidget);
  });

  testWidgets('unknown doctors and notes are not shown as zero', (t) async {
    await open(
      t,
      FakeAppointments(snap(names: null, doctors: null, notes: null)),
    );
    expect(find.textContaining('0 doctors'), findsNothing);
    expect(find.textContaining('No open questions'), findsNothing);
    expect(find.text('Keep a list to ask at your visit'), findsOneWidget);
    expect(find.text('Dr. Khan'), findsNothing);
  });

  testWidgets('known counts are shown', (t) async {
    await open(t, FakeAppointments(snap()));
    expect(find.text('1 doctor on file'), findsOneWidget);
    expect(find.text('2 open questions'), findsOneWidget);
  });

  testWidgets('load failure shows a message and retries', (t) async {
    final fake = FakeAppointments(snap())..error = StateError('boom');
    await open(t, fake);
    expect(f('appointments-error'), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);
    fake.error = null;
    await t.tap(f('appointments-retry'));
    await t.pumpAndSettle();
    expect(f('appointment-card-a1'), findsOneWidget);
  });

  testWidgets('read-only plan: add shows the plan dialog', (t) async {
    await open(t, FakeAppointments(snap(canWrite: false)));
    await t.tap(f('appointments-add'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('the add button has a name and is at least 44', (t) async {
    await open(t, FakeAppointments(snap()));
    expect(find.byTooltip('Add Appointment'), findsOneWidget);
    expect(t.getSize(f('appointments-add')).height, greaterThanOrEqualTo(44));
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            FakeAppointments(
              snap(
                names: {'d1': 'Dr. A very long doctor name that keeps going'},
              ),
            ),
            locale: Locale(code),
            screen: Size(w, 1800),
          );
          expect(t.takeException(), isNull);
          await t.tap(f('appointments-tab-past'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, FakeAppointments(snap()), screen: const Size(320, 2600));
      expect(t.takeException(), isNull);
    });
  });
}
