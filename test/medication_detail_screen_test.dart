import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/features/meds/medication_detail_screen.dart';
import 'package:med_remind_app/features/meds/meds_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:timezone/timezone.dart' as tz;

final _day = DateTime(2026, 11, 1);

/// 07:00 on 24 Nov 2026 (the phone's time): the 08:00 dose is still ahead.
DateTime clock() => DateTime(2026, 11, 24, 7);

Medication medicine({
  String name = 'Warfarin',
  Schedule? schedule,
  MedicationStatus status = MedicationStatus.active,
  String? archivedReason,
  MedicationSource source = MedicationSource.search,
}) {
  return Medication(
    id: 'm1',
    profileId: 'p1',
    name: name,
    strength: '5 MG',
    form: 'Tablet',
    doseAmount: 1,
    doseUnit: 'tablet',
    instructions: 'With water',
    rxcui: '855332',
    status: status,
    archivedReason: archivedReason,
    source: source,
    schedule:
        schedule ??
        Schedule(
          type: ScheduleType.daily,
          times: const ['08:00'],
          mealRelation: MealRelation.afterMeal,
          startDate: _day,
          endDate: DateTime(2026, 12, 20),
        ),
    createdAt: _day,
    createdBy: 'u0',
    updatedAt: _day,
    updatedBy: 'u0',
  );
}

tz.Location machineZone() {
  final offset = DateTime(2026, 11, 24, 8).timeZoneOffset;
  return tz.Location('machine', [-8640000000000000], [0], [
    tz.TimeZone(offset, isDst: false, abbreviation: 'M'),
  ]);
}

class FakeMeds implements MedsSource {
  Object? zoneError;
  Object? archiveError;
  final archived = <String>[];

  @override
  Stream<List<Medication>> watchActive(String profileId) =>
      Stream.value(const []);

  @override
  Stream<List<Medication>> watchArchived(String profileId) =>
      Stream.value(const []);

  @override
  Future<void> archive({
    required String profileId,
    required String medicationId,
    required String reason,
  }) async {
    if (archiveError != null) throw archiveError!;
    archived.add('$medicationId|$reason');
  }

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    if (zoneError != null) throw zoneError!;
    return machineZone();
  }
}

class FakeStock implements InventorySource {
  FakeStock([this.items = const []]);
  final List<InventoryItem> items;

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    yield items;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) async {}
}

InventoryItem lowStock() => InventoryItem(
  id: 'm1',
  medicationId: 'm1',
  medicineName: 'Warfarin',
  strength: '',
  medicineType: MedicineType.tablet,
  remainingQuantity: 2,
  packageQuantity: 60,
  unitsPerDay: 2,
  unitLabel: 'tablet',
  countKnown: true,
);

InventoryItem plentyStock() => InventoryItem(
  id: 'm1',
  medicationId: 'm1',
  medicineName: 'Warfarin',
  strength: '',
  medicineType: MedicineType.tablet,
  remainingQuantity: 120,
  packageQuantity: 120,
  unitsPerDay: 1,
  unitLabel: 'tablet',
  countKnown: true,
);

Future<FakeMeds> open(
  WidgetTester t,
  Medication? med, {
  Locale locale = const Locale('en'),
  Size screen = const Size(900, 3000),
  Stream<Medication?> Function()? stream,
  bool allergic = false,
  List<String> taking = const ['Warfarin'],
  Future<List<String>> Function(String)? names,
  FakeMeds? meds,
  List<InventoryItem> stock = const [],
}) async {
  t.view.physicalSize = screen;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final source = meds ?? FakeMeds();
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MedicationDetailScreen(
                    key: UniqueKey(),
                    profileId: 'p1',
                    medicationId: 'm1',
                    watchMedication: (_, _) =>
                        stream != null ? stream() : Stream.value(med),
                    allergenNames: (_) async => allergic ? const ['Warfarin'] : const [],
                    activeMedicineNames: names ?? (_) async => taking,
                    medsSource: source,
                    inventorySource: FakeStock(stock),
                    clock: clock,
                  ),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
  return source;
}

AppLocalizations l10nOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(MedicationDetailScreen)));

void main() {
  group('Medication details', () {
    testWidgets('shows the medicine and the schedule in words', (t) async {
      await open(t, medicine());
      expect(find.text('Medicine'), findsOneWidget);
      expect(find.text('5 MG'), findsOneWidget);
      expect(find.text('With water'), findsOneWidget);
      expect(find.text('From the medicine catalog'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      // Nothing for developers, nothing made up.
      expect(find.textContaining('RxNorm'), findsNothing);
      expect(find.textContaining('Phase A'), findsNothing);
      expect(find.textContaining('Blaze'), findsNothing);
      expect(find.text('Doses'), findsNothing);
      expect(find.textContaining('No doses generated'), findsNothing);
    });

    testWidgets('next dose line comes from the schedule', (t) async {
      await open(t, medicine());
      final text = t
          .widget<Text>(find.byKey(const Key('med-detail-next-dose')))
          .data!
          .replaceAll(RegExp(r'\s'), ' ');
      expect(text, startsWith('Today'));
      expect(text, contains('8:00'));
    });

    testWidgets('as-needed medicine has no next dose', (t) async {
      await open(
        t,
        medicine(
          schedule: Schedule(type: ScheduleType.prn, startDate: _day),
        ),
      );
      expect(find.text('Taken only when needed'), findsOneWidget);
    });

    testWidgets('no next dose line when the time zone is unknown', (t) async {
      final meds = FakeMeds()..zoneError = Exception('offline');
      await open(t, medicine(), meds: meds);
      expect(find.byKey(const Key('med-detail-next-dose')), findsNothing);
    });

    testWidgets('a course that already ended has no next dose', (t) async {
      await open(
        t,
        medicine(
          schedule: Schedule(
            type: ScheduleType.daily,
            times: const ['08:00'],
            startDate: DateTime(2026, 10, 1),
            endDate: DateTime(2026, 10, 10),
          ),
        ),
      );
      expect(find.text('No dose in the next 5 weeks'), findsOneWidget);
    });
  });

  group('Safety section', () {
    testWidgets('nothing found says so, with the limits of the check', (t) async {
      await open(t, medicine(name: 'Metformin'), taking: const ['Metformin']);
      expect(find.byKey(const Key('safety-none')), findsOneWidget);
      expect(find.byKey(const Key('safety-disclaimer')), findsOneWidget);
      expect(find.byKey(const Key('safety-allergy')), findsNothing);
      expect(find.byKey(const Key('safety-interaction')), findsNothing);
      expect(find.byKey(const Key('safety-low-stock')), findsNothing);
    });

    testWidgets('allergy on file is shown', (t) async {
      await open(t, medicine(), allergic: true);
      expect(find.byKey(const Key('safety-allergy')), findsOneWidget);
      expect(find.byKey(const Key('safety-none')), findsNothing);
    });

    testWidgets('interaction with another medicine of the profile', (t) async {
      await open(t, medicine(), taking: const ['Warfarin', 'Aspirin']);
      expect(find.byKey(const Key('safety-interaction')), findsOneWidget);
      expect(find.textContaining('Aspirin'), findsWidgets);
      expect(find.byKey(const Key('safety-none')), findsNothing);
    });

    testWidgets('the medicine itself is not its own interaction', (t) async {
      await open(t, medicine(), taking: const ['Warfarin']);
      expect(find.byKey(const Key('safety-interaction')), findsNothing);
    });

    testWidgets('low stock comes from the real count', (t) async {
      await open(t, medicine(), stock: [lowStock()]);
      expect(find.byKey(const Key('safety-low-stock')), findsOneWidget);
      expect(find.byKey(const Key('safety-none')), findsNothing);
    });

    testWidgets('plenty of stock is not reported as low', (t) async {
      await open(t, medicine(), stock: [plentyStock()]);
      expect(find.byKey(const Key('safety-low-stock')), findsNothing);
    });

    testWidgets('when it cannot be checked it says so, then retries', (
      t,
    ) async {
      var fail = true;
      await open(
        t,
        medicine(),
        names: (_) async {
          if (fail) throw Exception('offline');
          return const ['Warfarin'];
        },
      );
      expect(find.byKey(const Key('safety-failed')), findsOneWidget);
      expect(find.byKey(const Key('safety-none')), findsNothing);

      fail = false;
      await t.tap(find.byKey(const Key('safety-retry')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('safety-failed')), findsNothing);
      expect(find.byKey(const Key('safety-none')), findsOneWidget);
    });

    testWidgets('an archived medicine has no safety section', (t) async {
      await open(
        t,
        medicine(
          status: MedicationStatus.archived,
          archivedReason: Medication.discontinuedByUserCode,
        ),
      );
      expect(find.byKey(const Key('safety-none')), findsNothing);
      expect(find.byKey(const Key('safety-disclaimer')), findsNothing);
    });
  });

  group('Discontinue', () {
    testWidgets('confirm with a reason archives it and closes', (t) async {
      final meds = await open(t, medicine());
      await t.tap(find.byKey(const Key('med-detail-discontinue')));
      await t.pumpAndSettle();
      expect(find.text('Discontinue Warfarin?'), findsOneWidget);
      await t.enterText(
        find.byKey(const Key('discontinue-reason')),
        'Course completed',
      );
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 700));
      expect(meds.archived, ['m1|Course completed']);
      expect(find.byType(MedicationDetailScreen), findsNothing);
      expect(find.text('Warfarin moved to Archived'), findsOneWidget);
    });

    testWidgets('no reason saves the default code', (t) async {
      final meds = await open(t, medicine());
      await t.tap(find.byKey(const Key('med-detail-discontinue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(meds.archived, ['m1|${Medication.discontinuedByUserCode}']);
    });

    testWidgets('cancel archives nothing', (t) async {
      final meds = await open(t, medicine());
      await t.tap(find.byKey(const Key('med-detail-discontinue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('discontinue-cancel')));
      await t.pumpAndSettle();
      expect(meds.archived, isEmpty);
      expect(find.byType(MedicationDetailScreen), findsOneWidget);
    });

    testWidgets('a failure shows a message and stays on the screen', (t) async {
      final meds = FakeMeds()..archiveError = Exception('boom secret');
      await open(t, medicine(), meds: meds);
      await t.tap(find.byKey(const Key('med-detail-discontinue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pumpAndSettle();
      expect(find.byType(MedicationDetailScreen), findsOneWidget);
      expect(
        find.text('Could not discontinue medication. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
    });

    testWidgets('archived medicine: reason in words, no discontinue button', (
      t,
    ) async {
      await open(
        t,
        medicine(
          status: MedicationStatus.archived,
          archivedReason: Medication.discontinuedByUserCode,
        ),
      );
      expect(find.text('Archived'), findsOneWidget);
      expect(find.text('Discontinued by you'), findsOneWidget);
      expect(find.textContaining('discontinued_by_user'), findsNothing);
      expect(find.byKey(const Key('med-detail-discontinue')), findsNothing);
    });
  });

  group('States', () {
    testWidgets('not found', (t) async {
      await open(t, null);
      expect(find.text('Medicine not found'), findsOneWidget);
      expect(find.textContaining('may have been removed'), findsOneWidget);
    });

    testWidgets('a read failure shows a retry, never the raw error', (
      t,
    ) async {
      var fail = true;
      await open(
        t,
        medicine(),
        stream: () => fail
            ? Stream<Medication?>.error(AppException.fromAny('raw detail xyz'))
            : Stream.value(medicine()),
      );
      expect(find.byKey(const Key('med-detail-retry')), findsOneWidget);
      expect(find.textContaining('raw detail xyz'), findsNothing);
      fail = false;
      await t.tap(find.byKey(const Key('med-detail-retry')));
      await t.pumpAndSettle();
      expect(find.text('Medicine'), findsOneWidget);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(
            t,
            medicine(
              name: 'Warfarin sodium 5 MG oral tablet long name',
              source: MedicationSource.scan,
            ),
            locale: Locale(code),
            screen: Size(width, 900),
            allergic: true,
            taking: const ['Warfarin sodium 5 MG oral tablet long name'],
            stock: [lowStock()],
          );
          final l10n = l10nOf(t);
          expect(find.text(l10n.medDetSecMedicine), findsOneWidget);
          expect(find.text(l10n.medDetSecSchedule), findsOneWidget);
          expect(find.text(l10n.medDetSecSafety), findsOneWidget);
          expect(find.text(l10n.medDetActive), findsOneWidget);
          expect(find.text(l10n.medFormSourceScan), findsOneWidget);
          expect(find.byKey(const Key('safety-allergy')), findsOneWidget);
          expect(find.byKey(const Key('safety-low-stock')), findsOneWidget);
          expect(find.byKey(const Key('med-detail-next-dose')), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text still fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        medicine(),
        screen: const Size(320, 900),
        allergic: true,
        stock: [lowStock()],
      );
      expect(t.takeException(), isNull);
    });
  });
}
