import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/dose_zone.dart';
import 'package:med_remind_app/features/calendar/calendar_range.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  DoseZone.ensureData();

  final karachi = tz.getLocation('Asia/Karachi'); // UTC+5, no DST
  final newYork = tz.getLocation('America/New_York');

  group('dayOf', () {
    test('the day is the profile day, not the UTC day', () {
      // 20:00 UTC is 01:00 the next day in Karachi.
      final at = DateTime.utc(2026, 11, 19, 20);
      expect(CalendarRange.dayOf(karachi, at), DateTime(2026, 11, 20));
      expect(CalendarRange.dayOf(tz.UTC, at), DateTime(2026, 11, 19));
    });

    test('before midnight in the zone is still that day', () {
      final at = DateTime.utc(2026, 11, 19, 18, 59); // 23:59 in Karachi
      expect(CalendarRange.dayOf(karachi, at), DateTime(2026, 11, 19));
    });

    test('west of UTC the day is the earlier one', () {
      final at = DateTime.utc(2026, 11, 20, 3); // 22:00 on the 19th in New York
      expect(CalendarRange.dayOf(newYork, at), DateTime(2026, 11, 19));
    });

    test('a local DateTime is treated as the instant it is', () {
      final at = DateTime.utc(2026, 11, 19, 20).toLocal();
      expect(CalendarRange.dayOf(karachi, at), DateTime(2026, 11, 20));
    });
  });

  group('today', () {
    test('is the profile today', () {
      final now = DateTime.utc(2026, 11, 19, 20);
      expect(CalendarRange.today(karachi, now: now), DateTime(2026, 11, 20));
      expect(CalendarRange.today(newYork, now: now), DateTime(2026, 11, 19));
    });
  });

  group('days', () {
    test('one day: from its start to the start of the next', () {
      final r = CalendarRange.days(
        karachi,
        DateTime(2026, 11, 19),
        DateTime(2026, 11, 19),
      );
      expect(r.startUtc, DateTime.utc(2026, 11, 18, 19));
      expect(r.endUtc, DateTime.utc(2026, 11, 19, 19));
    });

    test('a month in Karachi', () {
      final r = CalendarRange.days(
        karachi,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      );
      expect(r.startUtc, DateTime.utc(2026, 10, 31, 19));
      expect(r.endUtc, DateTime.utc(2026, 11, 30, 19));
    });

    test('the time of day of the arguments does not matter', () {
      final a = CalendarRange.days(
        karachi,
        DateTime(2026, 11, 1, 23, 30),
        DateTime(2026, 11, 3, 1),
      );
      final b = CalendarRange.days(
        karachi,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 3),
      );
      expect(a.startUtc, b.startUtc);
      expect(a.endUtc, b.endUtc);
    });

    test('across a clock change a day is 25 hours long', () {
      // New York falls back on 2026-11-01.
      final r = CalendarRange.days(
        newYork,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 1),
      );
      expect(r.endUtc.difference(r.startUtc), const Duration(hours: 25));
    });

    test('every instant of the range maps to a day inside it', () {
      final r = CalendarRange.days(
        newYork,
        DateTime(2026, 3, 1),
        DateTime(2026, 3, 31),
      );
      expect(CalendarRange.dayOf(newYork, r.startUtc), DateTime(2026, 3, 1));
      expect(
        CalendarRange.dayOf(
          newYork,
          r.endUtc.subtract(const Duration(seconds: 1)),
        ),
        DateTime(2026, 3, 31),
      );
      expect(CalendarRange.dayOf(newYork, r.endUtc), DateTime(2026, 4, 1));
    });
  });
}
