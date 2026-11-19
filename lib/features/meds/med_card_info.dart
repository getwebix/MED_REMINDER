import 'package:timezone/timezone.dart' as tz;

import '../../core/dose_engine.dart';
import '../../models/medication.dart';
import '../../models/schedule.dart';
import 'inventory_data.dart';

/// What the Meds card knows about one medicine, worked out from facts:
/// the next scheduled dose (from the schedule), the days of supply left (from
/// the stock) and the progress of a course (from its end date).
///
/// Every part can be unknown; the card then leaves that line out. Nothing is
/// invented: an as-needed medicine has no "next dose", stock that was never
/// counted has no "days left", and a medicine with no end date is not a course.
class MedCardInfo {
  const MedCardInfo({
    this.nextDoseAt,
    this.stock,
    this.courseDay,
    this.courseTotalDays,
    this.courseEndDate,
  });

  /// The next dose, as an instant (UTC). Which doses exist, and at what
  /// wall-clock times, is decided in the profile's zone; how it is SHOWN is
  /// the phone's local time (like Home), see [localDayOffset].
  final DateTime? nextDoseAt;

  /// How many calendar days from [now] the next dose falls, in the phone's
  /// local time (the time the card shows): 0 today, 1 tomorrow, ... Null when
  /// there is no next dose.
  int? localDayOffset(DateTime now) {
    final at = nextDoseAt;
    if (at == null) return null;
    final a = at.toLocal();
    final n = now.toLocal();
    return DateTime.utc(
      a.year,
      a.month,
      a.day,
    ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }

  /// The stock of this medicine, when the inventory knows it.
  final InventoryItem? stock;

  /// "Day X of Y" of a course, and the last day (a calendar date).
  final int? courseDay;
  final int? courseTotalDays;
  final DateTime? courseEndDate;

  /// How far ahead to look for the next dose (a "2 weeks on, 1 week off"
  /// pattern still finds its next day).
  static const int lookAheadDays = 35;

  /// A count was recorded for this medicine.
  bool get hasStock => stock != null && stock!.countKnown;

  /// Days of supply left; null when the count or the daily use is not known.
  int? get daysLeft {
    final s = stock;
    if (s == null || !s.hasSupplyEstimate) return null;
    return s.estimatedDaysRemaining;
  }

  /// Low only when it is known to be.
  bool get isLowStock => hasStock && stock!.isLowStock;

  /// Share of the package that is left (0 to 1); null when no count.
  double? get supplyProgress => hasStock ? stock!.supplyProgress : null;

  /// A medicine taken for a set number of days.
  bool get isCourse => courseTotalDays != null && courseDay != null;

  /// 0 to 1 through the course; null when it is not a course.
  double? get courseProgress {
    if (!isCourse || courseTotalDays! <= 0) return null;
    return (courseDay! / courseTotalDays!).clamp(0.0, 1.0);
  }

  /// Whether there is anything to show about the supply.
  bool get hasSupplyInfo => hasStock;

  static MedCardInfo build({
    required Medication medication,
    InventoryItem? stock,
    required tz.Location zone,
    required DateTime now,
  }) {
    // ---- next dose: the schedule expanded in the profile's zone
    DateTime? next;

    final today = DoseEngine.todayIn(zone, now: now);
    final doses = DoseEngine.generateDoses(
      medication: medication,
      profileId: medication.profileId,
      missedAfterMin: 0,
      from: today,
      to: today.add(const Duration(days: lookAheadDays)),
      zone: zone,
      now: now,
    );
    // The earliest dose that is not in the past. (The engine lists the times
    // in the order they were saved, which need not be sorted.)
    final nowUtc = now.toUtc();
    for (final dose in doses) {
      final at = dose.scheduledAt.toUtc();
      if (at.isBefore(nowUtc)) continue;
      if (next == null || at.isBefore(next)) next = at;
    }
    // ---- course: only a schedule with an end date is one
    int? day;
    int? total;
    DateTime? end;
    final schedule = medication.schedule;
    if (schedule.type != ScheduleType.prn && schedule.endDate != null) {
      final start = DateTime.utc(
        schedule.startDate.year,
        schedule.startDate.month,
        schedule.startDate.day,
      );
      end = DateTime.utc(
        schedule.endDate!.year,
        schedule.endDate!.month,
        schedule.endDate!.day,
      );
      total = end.difference(start).inDays + 1;
      if (total > 0) {
        day = (today.difference(start).inDays + 1).clamp(1, total);
      } else {
        total = null;
        end = null;
      }
    }

    return MedCardInfo(
      nextDoseAt: next,
      stock: stock,
      courseDay: day,
      courseTotalDays: total,
      courseEndDate: end,
    );
  }
}
