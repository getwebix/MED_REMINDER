import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/repositories/dose_repository.dart';

void main() {
  final at = DateTime.utc(2026, 1, 1, 8);
  DateTime min(int m) => at.add(Duration(minutes: m));

  DateTime deadline({required int until, int miss = 60, int? previous}) =>
      DoseRepository.snoozedDeadline(
        scheduledAt: at,
        missDeadline: min(miss),
        previousSnooze: previous == null ? null : min(previous),
        snoozedUntil: min(until),
      );

  test('the same time to answer, counted from the new reminder', () {
    expect(deadline(until: 15), min(75));
  });

  test('a second snooze does not shrink or stack the time', () {
    expect(deadline(until: 30, previous: 15, miss: 75), min(90));
  });

  test('stops at two hours after the dose time', () {
    expect(deadline(until: 90), min(120));
  });

  test('is never already missed when the snoozed reminder rings', () {
    expect(deadline(until: 125, miss: 120, previous: 110), min(135));
    // A dose snoozed by the old code: deadline equal to the snooze time.
    expect(deadline(until: 30, previous: 15, miss: 15), min(40));
  });

  test('never moves earlier than it already was', () {
    expect(deadline(until: 10, miss: 240), min(240));
  });
}
