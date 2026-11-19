import 'package:flutter/widgets.dart' show Locale;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/inventory/inventory_repository.dart'
    as record;
import 'package:med_remind_app/core/inventory/units_per_day.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

final _date = DateTime(2026, 11, 19);

Medication med(
  String id, {
  ScheduleType type = ScheduleType.daily,
  List<String> times = const ['08:00', '20:00'],
  List<int> weekdays = const [],
  int? cycleOn,
  int? cycleOff,
  double? doseAmount,
  String name = 'Metformin',
}) {
  return Medication(
    id: id,
    profileId: 'p',
    name: name,
    doseAmount: doseAmount,
    schedule: Schedule(
      type: type,
      times: times,
      weekdays: weekdays,
      cycleOn: cycleOn,
      cycleOff: cycleOff,
      startDate: _date,
    ),
    createdAt: _date,
    createdBy: 'u',
    updatedAt: _date,
    updatedBy: 'u',
  );
}

record.InventoryItem stock({
  String id = 'm1',
  String name = 'Metformin',
  String form = 'Tablet',
  int remaining = 20,
  int? package,
  int? perDay,
  String? unit,
  int threshold = 7,
  bool known = true,
}) {
  return record.InventoryItem(
    id: id,
    medicationId: id,
    memberId: 'p',
    medicineName: name,
    strength: '500mg',
    medicineType: form,
    remainingQuantity: remaining,
    packageQuantity: package,
    unitsPerDay: perDay,
    unitLabel: unit,
    lowStockThresholdDays: threshold,
    countKnown: known,
  );
}

class FakeInventoryRepository implements record.InventoryRepository {
  final controller = StreamController<List<record.InventoryItem>>();
  final adjustments = <Map<String, Object?>>[];

  @override
  Stream<List<record.InventoryItem>> watchInventory(String memberId) =>
      controller.stream;

  @override
  Future<void> adjustQuantity({
    required String memberId,
    required String medicationId,
    required int delta,
    required String reason,
    String? doseId,
  }) async {
    adjustments.add({
      'memberId': memberId,
      'medicationId': medicationId,
      'delta': delta,
      'reason': reason,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('UnitsPerDay.estimate', () {
    test('daily: times per day x dose', () {
      expect(UnitsPerDay.estimate(med('a')), 2);
      expect(UnitsPerDay.estimate(med('a', doseAmount: 2)), 4);
      expect(UnitsPerDay.estimate(med('a', times: ['09:00'])), 1);
    });

    test('a missing dose counts as one unit', () {
      expect(UnitsPerDay.estimate(med('a', doseAmount: null)), 2);
    });

    test('some weekdays: spread over the week', () {
      final m = med(
        'a',
        type: ScheduleType.weekdays,
        times: ['09:00'],
        weekdays: [1, 3, 5],
      );
      expect(UnitsPerDay.estimate(m), closeTo(3 / 7, 1e-9));
    });

    test('a cycle: on-days over the whole cycle', () {
      final m = med(
        'a',
        type: ScheduleType.cyclical,
        times: ['09:00'],
        cycleOn: 21,
        cycleOff: 7,
      );
      expect(UnitsPerDay.estimate(m), closeTo(21 / 28, 1e-9));
    });

    test('as-needed, taper, no times or a zero dose cannot be known', () {
      expect(UnitsPerDay.estimate(med('a', type: ScheduleType.prn)), isNull);
      expect(UnitsPerDay.estimate(med('a', type: ScheduleType.taper)), isNull);
      expect(UnitsPerDay.estimate(med('a', times: [])), isNull);
      expect(UnitsPerDay.estimate(med('a', doseAmount: 0)), isNull);
      expect(
        UnitsPerDay.estimate(
          med('a', type: ScheduleType.weekdays, weekdays: []),
        ),
        isNull,
      );
      expect(
        UnitsPerDay.estimate(med('a', type: ScheduleType.cyclical)),
        isNull,
      );
    });
  });

  group('InventoryItem.fromRecord', () {
    test('uses what the record says', () {
      final i = InventoryItem.fromRecord(
        stock(remaining: 20, package: 60, perDay: 2, unit: 'capsule'),
      );
      expect(i.remainingQuantity, 20);
      expect(i.packageQuantity, 60);
      expect(i.unitsPerDay, 2);
      expect(i.unitLabel, 'capsule');
      expect(i.medicineType, MedicineType.tablet);
      expect(i.displayName, 'Metformin 500mg');
    });

    test('the schedule estimate fills in a missing units per day', () {
      final i = InventoryItem.fromRecord(
        stock(remaining: 20),
        estimatedUnitsPerDay: 2,
      );
      expect(i.hasSupplyEstimate, isTrue);
      expect(i.estimatedDaysRemaining, 10);
    });

    test('a record value beats the estimate', () {
      final i = InventoryItem.fromRecord(
        stock(remaining: 20, perDay: 1),
        estimatedUnitsPerDay: 4,
      );
      expect(i.unitsPerDay, 1);
    });

    test('a missing package becomes a 30-day supply', () {
      final i = InventoryItem.fromRecord(
        stock(remaining: 20),
        estimatedUnitsPerDay: 2,
      );
      expect(i.packageQuantity, 60);
      expect(i.supplyProgress, closeTo(1 / 3, 1e-9));
    });

    test('no package and no estimate: the bar compares with what is there', () {
      final i = InventoryItem.fromRecord(stock(remaining: 20));
      expect(i.packageQuantity, 20);
    });

    test('the unit comes from the form when the record has none', () {
      expect(
        InventoryItem.fromRecord(stock(form: 'Capsule')).unitLabel,
        'capsule',
      );
      expect(
        InventoryItem.fromRecord(stock(form: 'Drops')).unitLabel,
        'bottle',
      );
      expect(
        InventoryItem.fromRecord(stock(form: 'Injection', unit: '  '))
            .unitLabel,
        'dose',
      );
    });
  });

  group('low stock', () {
    test('known daily use: low at or under the alert days', () {
      InventoryItem item(int remaining) => InventoryItem.fromRecord(
        stock(remaining: remaining, perDay: 2, threshold: 7),
      );
      expect(item(14).isLowStock, isTrue, reason: '7 days');
      expect(item(15).isLowStock, isTrue, reason: '7 days (floor)');
      expect(item(16).isLowStock, isFalse, reason: '8 days');
    });

    test('unknown daily use: only an empty stock is low (no "~0 days")', () {
      expect(InventoryItem.fromRecord(stock(remaining: 5)).isLowStock, isFalse);
      expect(InventoryItem.fromRecord(stock(remaining: 0)).isLowStock, isTrue);
    });

    test('the summary counts', () {
      final items = [
        InventoryItem.fromRecord(stock(id: 'a', remaining: 2, perDay: 2)),
        InventoryItem.fromRecord(stock(id: 'b', remaining: 90, perDay: 2)),
        InventoryItem.fromRecord(stock(id: 'c', remaining: 0)),
      ];
      expect(InventoryData.lowStockCount(items), 2);
      expect(InventoryData.okCount(items), 1);
    });
  });

  group('a count that was never set', () {
    InventoryItem unknown({int? perDay = 2}) => InventoryItem.fromRecord(
      stock(remaining: 0, perDay: perDay, known: false),
    );

    test('is carried from the record', () {
      expect(unknown().countKnown, isFalse);
      expect(InventoryItem.fromRecord(stock()).countKnown, isTrue);
    });

    test('is neither low nor counted as low in the summary', () {
      final u = unknown();
      expect(u.isLowStock, isFalse);
      expect(InventoryData.lowStockCount([u]), 0);
    });

    test('has no days of supply and an empty bar', () {
      final u = unknown();
      expect(u.hasSupplyEstimate, isFalse);
      expect(u.supplyProgress, 0);
    });

    test('says so instead of "0 tablets"', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(unknown().supplyLabelFor(l10n), 'Count not set');
    });

    test('a counted 0 is still low (not the same thing)', () {
      expect(
        InventoryItem.fromRecord(stock(remaining: 0, perDay: 2)).isLowStock,
        isTrue,
      );
    });
  });

  group('supply label', () {
    test('with and without the days', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final known = InventoryItem.fromRecord(
        stock(remaining: 20, perDay: 2, unit: 'tablet'),
      );
      expect(known.supplyLabelFor(l10n), contains('20'));
      expect(known.supplyLabelFor(l10n), contains('10'));

      final unknown = InventoryItem.fromRecord(
        stock(remaining: 20, unit: 'tablet'),
      );
      expect(unknown.supplyLabelFor(l10n), isNot(contains('~')));
      expect(unknown.supplyLabelFor(l10n), contains('20'));
    });
  });

  group('combineInventory', () {
    test('joins by medication id and sorts by name', () {
      final items = combineInventory(
        [
          stock(id: 'b', name: 'Zinc', remaining: 10),
          stock(id: 'a', name: 'aspirin', remaining: 10),
        ],
        [
          med('a', times: ['08:00']),
          med('b', times: ['08:00', '20:00']),
        ],
      );
      expect(items.map((i) => i.medicineName), ['aspirin', 'Zinc']);
      expect(items[0].unitsPerDay, 1);
      expect(items[1].unitsPerDay, 2);
    });

    test('a medication that is missing leaves the estimate unknown', () {
      final items = combineInventory([stock(id: 'x')], const []);
      expect(items.single.hasSupplyEstimate, isFalse);
    });
  });

  group('FirebaseInventorySource', () {
    test('setCount saves the DIFFERENCE with a reason', () async {
      final repo = FakeInventoryRepository();
      final source = FirebaseInventorySource(
        inventory: repo,
        medications: (_) => const Stream.empty(),
      );
      final item = InventoryItem.fromRecord(stock(remaining: 20));

      await source.setCount(profileId: 'p', item: item, newQuantity: 50);
      await source.setCount(
        profileId: 'p',
        item: item,
        newQuantity: 5,
        reason: 'refill',
      );

      expect(repo.adjustments[0], {
        'memberId': 'p',
        'medicationId': 'm1',
        'delta': 30,
        'reason': 'manual_adjustment',
      });
      expect(repo.adjustments[1]['delta'], -15);
      expect(repo.adjustments[1]['reason'], 'refill');
    });

    test('watch waits for the stock, then follows both streams', () async {
      final repo = FakeInventoryRepository();
      final meds = StreamController<List<Medication>>();
      final source = FirebaseInventorySource(
        inventory: repo,
        medications: (_) => meds.stream,
      );

      final seen = <List<InventoryItem>>[];
      final sub = source.watch('p').listen(seen.add);

      // Medications first: nothing to show yet.
      meds.add([
        med('m1', times: ['08:00', '20:00']),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(seen, isEmpty);

      repo.controller.add([stock(remaining: 20)]);
      await Future<void>.delayed(Duration.zero);
      expect(seen.length, 1);
      expect(seen.last.single.unitsPerDay, 2);

      // A change in the medication (one dose a day) updates the estimate.
      meds.add([
        med('m1', times: ['08:00']),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(seen.last.single.unitsPerDay, 1);

      await sub.cancel();
    });

    test('a failing medication stream does not stop the list', () async {
      final repo = FakeInventoryRepository();
      final source = FirebaseInventorySource(
        inventory: repo,
        medications: (_) => Stream<List<Medication>>.error(StateError('x')),
      );
      final seen = <List<InventoryItem>>[];
      final sub = source.watch('p').listen(seen.add);

      repo.controller.add([stock()]);
      await Future<void>.delayed(Duration.zero);
      expect(seen.single.single.hasSupplyEstimate, isFalse);
      await sub.cancel();
    });

    test('a failing stock stream is reported', () async {
      final repo = FakeInventoryRepository();
      final source = FirebaseInventorySource(
        inventory: repo,
        medications: (_) => const Stream.empty(),
      );
      final errors = <Object>[];
      final sub = source.watch('p').listen((_) {}, onError: errors.add);

      repo.controller.addError(StateError('denied'));
      await Future<void>.delayed(Duration.zero);
      expect(errors, hasLength(1));
      await sub.cancel();
    });
  });
}
