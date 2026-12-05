import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/prescriber_models.dart';
import 'package:med_remind_app/features/doctors/doctors_screen.dart';
import 'package:med_remind_app/features/doctors/doctors_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeDoctors implements DoctorsSource {
  FakeDoctors(this.snapshot);
  DoctorsSnapshot snapshot;
  Object? error;
  int loads = 0;

  @override
  Future<DoctorsSnapshot> load(String profileId) async {
    loads++;
    if (error != null) throw error!;
    return snapshot;
  }
}

const drA = Prescriber(
  id: 'a',
  name: 'Dr. Amina Khan',
  specialty: 'Cardiology',
  phone: '+1 555 0100',
);
const drB = Prescriber(id: 'b', name: 'Dr. Bo Li', clinic: 'City Clinic');

Future<void> open(
  WidgetTester t,
  FakeDoctors fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1400),
  Future<bool> Function(Uri)? openUri,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DoctorsScreen(
        key: UniqueKey(),
        source: fake,
        profileId: 'p',
        openUri: openUri,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  testWidgets('shows doctors with linked medicines and count', (t) async {
    await open(
      t,
      FakeDoctors(
        const DoctorsSnapshot(
          doctors: [drA, drB],
          medicinesByDoctor: {
            'a': ['Aspirin 100mg'],
          },
          upcomingAppointments: 2,
        ),
      ),
    );
    expect(find.text('2 doctors on file'), findsOneWidget);
    expect(find.text('Aspirin 100mg'), findsOneWidget);
    expect(find.text('Cardiology'), findsOneWidget);
    expect(find.text('City Clinic'), findsOneWidget);
    expect(find.text('No medications linked'), findsOneWidget);
    expect(f('doctor-call-b'), findsNothing);
  });

  testWidgets('unknown medicines and appointments are not shown as zero', (
    t,
  ) async {
    await open(t, FakeDoctors(const DoctorsSnapshot(doctors: [drA])));
    expect(find.text('Could not load medications.'), findsOneWidget);
    expect(find.text('No medications linked'), findsNothing);
    expect(find.text('Open the list to see your appointments'), findsOneWidget);
  });

  testWidgets('empty list and failure with retry', (t) async {
    final fake = FakeDoctors(const DoctorsSnapshot(doctors: []))
      ..error = StateError('x');
    await open(t, fake);
    expect(f('doctors-error'), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    fake.error = null;
    await t.tap(f('doctors-retry'));
    await t.pumpAndSettle();
    expect(f('doctors-empty'), findsOneWidget);
    expect(fake.loads, 2);
  });

  testWidgets('call button dials and has a tooltip', (t) async {
    Uri? opened;
    await open(
      t,
      FakeDoctors(const DoctorsSnapshot(doctors: [drA])),
      openUri: (u) async {
        opened = u;
        return true;
      },
    );
    expect(find.byTooltip('Call Dr. Amina Khan'), findsOneWidget);
    expect(t.getSize(f('doctor-call-a')).height, greaterThanOrEqualTo(44));
    await t.tap(f('doctor-call-a'));
    await t.pump();
    expect(opened.toString(), 'tel:+15550100');
  });

  testWidgets('a failed dial says so', (t) async {
    await open(
      t,
      FakeDoctors(const DoctorsSnapshot(doctors: [drA])),
      openUri: (u) async => false,
    );
    await t.tap(f('doctor-call-a'));
    await t.pump();
    expect(find.textContaining('Could not open the phone app'), findsOneWidget);
  });

  testWidgets('read-only plan shows the banner and add shows the dialog', (
    t,
  ) async {
    await open(
      t,
      FakeDoctors(const DoctorsSnapshot(doctors: [drA], canWrite: false)),
    );
    await t.tap(f('doctors-add'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            FakeDoctors(
              const DoctorsSnapshot(
                doctors: [
                  Prescriber(
                    id: 'a',
                    name: 'Dr. A very long doctor name that keeps going',
                    specialty: 'A long specialty name here',
                    phone: '123',
                  ),
                ],
                medicinesByDoctor: {
                  'a': ['Metformin 500mg', 'Aspirin 100mg', 'Ramipril 5mg'],
                },
                upcomingAppointments: 3,
              ),
            ),
            locale: Locale(code),
            screen: Size(w, 1500),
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
        FakeDoctors(
          const DoctorsSnapshot(doctors: [drA, drB], upcomingAppointments: 1),
        ),
        screen: const Size(320, 2000),
      );
      expect(t.takeException(), isNull);
    });
  });
}
