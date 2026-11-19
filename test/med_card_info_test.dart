import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/inventory/inventory_repository.dart'
    as record;
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/med_card_info.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

late tz.Location karachi; // UTC+5, no daylight saving
late tz.Location newYork;

DateTime utc(int y, int m, int d, int h, [int min = 0]) =>
    DateTime.utc(y, m, d, h, min);

Medication med({
  ScheduleType type = ScheduleType.daily,
  List<String> times = const ['08:00'],
  List<int> weekdays = const [],
  DateTime? start,
  DateTime? end,
  int? cycleOn,
  int? cycleOff,
  DateTime? cycleStart,
  double? doseAmount,
}) {
  final startDate = start ?? DateTime(2026, 1, 1);
  return Medication(
    id: 'm1',
    profileId: 'p',
    name: 'Metformin',
    doseAmount: doseAmount,
    schedule: Schedule(
      type: type,
      times: times,
      weekdays: weekdays,
      startDate: startDate,
      endDate: end,
      cycleOn: cycleOn,
      cycleOff: cycleOff,
      cycleStart: cycleStart,
    ),
    createdAt: startDate,
    createdBy: 'u',
    updatedAt: startDate,
    updatedBy: 'u',
  );
}

InventoryItem stock({
  int remaining = 20,
  int perDay = 2,
  bool known = true,
  int threshold = 7,
}) {
  return InventoryItem.fromRecord(
    record.InventoryItem(
      id: 'm1',
      medicationId: 'm1',
      memberId: 'p',
      medicineName: 'Metformin',
      strength: '',
      medicineType: 'Tablet',
      remainingQuantity: remaining,
      unitsPerDay: perDay,
      lowStockThresholdDays: threshold,
      countKnown: known,
    ),
  );
}

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    karachi = tz.getLocation('Asia/Karachi');
    newYork = tz.getLocation('America/New_York');
  });

  group('next dose', () {
    test('later today', () {
      // 06:00 in Karachi = 01:00 UTC; the 08:00 dose is 03:00 UTC.
      final i = MedCardInfo.build(
        medication: med(),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.nextDoseAt, utc(2026, 11, 19, 3));
    });

    test('a dose exactly now still counts as next', () {
      final i = MedCardInfo.build(
        medication: med(),
        zone: karachi,
        now: utc(2026, 11, 19, 3),
      );
      expect(i.nextDoseAt, utc(2026, 11, 19, 3));
    });

    test('after today\'s last dose it is tomorrow', () {
      // 09:00 Karachi (04:00 UTC): 08:00 has passed.
      final i = MedCardInfo.build(
        medication: med(),
        zone: karachi,
        now: utc(2026, 11, 19, 4),
      );
      expect(i.nextDoseAt, utc(2026, 11, 20, 3));
    });

    test('the earliest of several times a day', () {
      final i = MedCardInfo.build(
        medication: med(times: ['20:00', '08:00', '14:00']),
        zone: karachi,
        now: utc(2026, 11, 19, 4), // 09:00 Karachi
      );
      expect(i.nextDoseAt, utc(2026, 11, 19, 9)); // 14:00 Karachi
    });

    test('doses are at the PROFILE\'s wall-clock time', () {
      // 2026-11-19 22:00 UTC is already the 20th, 03:00, in Karachi.
      final i = MedCardInfo.build(
        medication: med(times: ['08:00']),
        zone: karachi,
        now: utc(2026, 11, 19, 22),
      );
      expect(i.nextDoseAt, utc(2026, 11, 20, 3));
    });

    test('days of the week: the next chosen day', () {
      // 2026-11-19 is a Thursday. Only Mondays: next is Mon 2026-11-23.
      final i = MedCardInfo.build(
        medication: med(type: ScheduleType.weekdays, weekdays: [1]),
        zone: karachi,
        now: utc(2026, 11, 19, 4),
      );
      expect(i.nextDoseAt, utc(2026, 11, 23, 3));
    });

    test('a long gap in a cycle is still found', () {
      // 1 day on, 20 off: after the on-day the next dose is 20 days away.
      final i = MedCardInfo.build(
        medication: med(
          type: ScheduleType.cyclical,
          cycleOn: 1,
          cycleOff: 20,
          cycleStart: DateTime(2026, 11, 19),
        ),
        zone: karachi,
        now: utc(2026, 11, 19, 4),
      );
      expect(i.nextDoseAt, utc(2026, 12, 10, 3));
    });

    test('as-needed has no next dose', () {
      final i = MedCardInfo.build(
        medication: med(type: ScheduleType.prn),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.nextDoseAt, isNull);
    });

    test('a finished course has no next dose', () {
      final i = MedCardInfo.build(
        medication: med(end: DateTime(2026, 11, 10)),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.nextDoseAt, isNull);
    });

    test('a course that has not started yet: the first day', () {
      final i = MedCardInfo.build(
        medication: med(
          start: DateTime(2026, 11, 25),
          end: DateTime(2026, 12, 5),
        ),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.nextDoseAt, utc(2026, 11, 25, 3));
    });

    test('daylight saving: the wall-clock time is kept', () {
      // New York: clocks go forward on 2026-03-08. 08:00 stays 08:00 local.
      final i = MedCardInfo.build(
        medication: med(),
        zone: newYork,
        now: utc(2026, 3, 8, 4), // 23:00 EST on the 7th
      );
      expect(i.nextDoseAt, utc(2026, 3, 8, 12)); // 08:00 EDT = 12:00 UTC
    });
  });

  group('localDayOffset (the day on the PHONE)', () {
    // Built from local DateTimes, so the result is the same on any machine.
    MedCardInfo at(DateTime local) => MedCardInfo(nextDoseAt: local.toUtc());

    test('same day, tomorrow, later', () {
      final now = DateTime(2026, 11, 19, 9);
      expect(at(DateTime(2026, 11, 19, 20)).localDayOffset(now), 0);
      expect(at(DateTime(2026, 11, 20, 8)).localDayOffset(now), 1);
      expect(at(DateTime(2026, 11, 23, 8)).localDayOffset(now), 4);
    });

    test('around midnight it is the calendar day that counts', () {
      expect(
        at(DateTime(2026, 11, 20, 0, 5))
            .localDayOffset(DateTime(2026, 11, 19, 23, 55)),
        1,
      );
      expect(
        at(DateTime(2026, 11, 19, 23, 59))
            .localDayOffset(DateTime(2026, 11, 19, 0, 1)),
        0,
      );
    });

    test('across a month and a year end', () {
      expect(
        at(DateTime(2027, 1, 1, 8)).localDayOffset(DateTime(2026, 12, 31, 20)),
        1,
      );
    });

    test('no next dose: null', () {
      expect(
        const MedCardInfo().localDayOffset(DateTime(2026, 11, 19)),
        isNull,
      );
    });
  });

  group('course', () {
    test('no end date: not a course', () {
      final i = MedCardInfo.build(
        medication: med(),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.isCourse, isFalse);
      expect(i.courseProgress, isNull);
    });

    test('day X of Y, counting both ends', () {
      // 10-day course from Nov 16 to Nov 25; Nov 19 is day 4.
      final i = MedCardInfo.build(
        medication: med(
          start: DateTime(2026, 11, 16),
          end: DateTime(2026, 11, 25),
        ),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.isCourse, isTrue);
      expect(i.courseTotalDays, 10);
      expect(i.courseDay, 4);
      expect(i.courseProgress, closeTo(0.4, 1e-9));
      expect(i.courseEndDate, DateTime.utc(2026, 11, 25));
    });

    test('the last day is day Y', () {
      final i = MedCardInfo.build(
        medication: med(
          start: DateTime(2026, 11, 16),
          end: DateTime(2026, 11, 25),
        ),
        zone: karachi,
        now: utc(2026, 11, 25, 1),
      );
      expect(i.courseDay, 10);
      expect(i.courseProgress, 1.0);
    });

    test('before it starts it is day 1; after it ended it stays at Y', () {
      final before = MedCardInfo.build(
        medication: med(
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 10),
        ),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(before.courseDay, 1);

      final after = MedCardInfo.build(
        medication: med(
          start: DateTime(2026, 11, 1),
          end: DateTime(2026, 11, 10),
        ),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(after.courseDay, 10);
    });

    test('as-needed with an end date is not a course', () {
      final i = MedCardInfo.build(
        medication: med(type: ScheduleType.prn, end: DateTime(2026, 12, 1)),
        zone: karachi,
        now: utc(2026, 11, 19, 1),
      );
      expect(i.isCourse, isFalse);
    });
  });

  group('supply', () {
    MedCardInfo withStock(InventoryItem? s) => MedCardInfo.build(
      medication: med(),
      stock: s,
      zone: karachi,
      now: utc(2026, 11, 19, 1),
    );

    test('no stock record: no supply facts, not low', () {
      final i = withStock(null);
      expect(i.hasSupplyInfo, isFalse);
      expect(i.daysLeft, isNull);
      expect(i.isLowStock, isFalse);
      expect(i.supplyProgress, isNull);
    });

    test('a count that was never set is NOT low and has no days', () {
      final i = withStock(stock(remaining: 0, known: false));
      expect(i.hasStock, isFalse);
      expect(i.isLowStock, isFalse);
      expect(i.daysLeft, isNull);
    });

    test('a counted 0 IS low', () {
      final i = withStock(stock(remaining: 0));
      expect(i.hasStock, isTrue);
      expect(i.isLowStock, isTrue);
      expect(i.daysLeft, 0);
    });

    test('days left and low stock follow the alert days', () {
      expect(withStock(stock(remaining: 40)).daysLeft, 20);
      expect(withStock(stock(remaining: 40)).isLowStock, isFalse);
      expect(withStock(stock(remaining: 14)).isLowStock, isTrue);
    });

    test('a count without a known daily use shows no days', () {
      final i = withStock(stock(remaining: 10, perDay: 0));
      expect(i.hasStock, isTrue);
      expect(i.daysLeft, isNull);
      expect(i.isLowStock, isFalse);
    });

    test('progress is the share of the package', () {
      final i = withStock(stock(remaining: 30));
      expect(i.supplyProgress, closeTo(0.5, 1e-9));
    });
  });
}
