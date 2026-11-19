import '../../models/medication.dart';
import '../../models/schedule.dart';

/// How many units (tablets, capsules, doses) a person uses per day, worked out
/// from the medication's schedule. Used when the stock was never given an
/// explicit "units per day", so "days left" can still be estimated.
///
/// Returns null when it cannot be known (as-needed medicines, a taper whose
/// dose changes, or a schedule without times): the screen then says so instead
/// of inventing a number.
class UnitsPerDay {
  UnitsPerDay._();

  static double? estimate(Medication medication) {
    final schedule = medication.schedule;
    final timesPerDay = schedule.times.length;
    if (timesPerDay == 0) return null;

    final dose = medication.doseAmount ?? 1;
    if (dose <= 0) return null;

    switch (schedule.type) {
      case ScheduleType.daily:
        return timesPerDay * dose;
      case ScheduleType.weekdays:
        final days = schedule.weekdays.toSet().length;
        if (days == 0) return null;
        return timesPerDay * dose * days / 7;
      case ScheduleType.cyclical:
        final on = schedule.cycleOn ?? 0;
        final off = schedule.cycleOff ?? 0;
        if (on <= 0 || on + off <= 0) return null;
        return timesPerDay * dose * on / (on + off);
      case ScheduleType.prn:
      case ScheduleType.taper:
        return null;
    }
  }
}
