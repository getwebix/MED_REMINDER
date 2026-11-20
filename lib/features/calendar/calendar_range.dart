import 'package:timezone/timezone.dart' as tz;

import '../../core/dose_engine.dart';

/// Which calendar day a dose belongs to, and what instants a run of days
/// covers, in the PROFILE's time zone (the zone its doses are generated in).
///
/// The phone's own zone is not used: a dose at 23:30 in the profile's zone is
/// on that day for the schedule, whatever the phone says.
class CalendarRange {
  CalendarRange._();

  /// The day (date only, no time) of [instantUtc] in [zone].
  static DateTime dayOf(tz.Location zone, DateTime instantUtc) {
    final t = tz.TZDateTime.from(instantUtc.toUtc(), zone);
    return DateTime(t.year, t.month, t.day);
  }

  /// Today in [zone] (date only).
  static DateTime today(tz.Location zone, {DateTime? now}) {
    final t = DoseEngine.todayIn(zone, now: now);
    return DateTime(t.year, t.month, t.day);
  }

  /// The instants that cover the whole days [from] to [to] (both included,
  /// only their year, month and day count): [startUtc] is the start of [from]
  /// in [zone], [endUtc] (exclusive) the start of the day after [to].
  static ({DateTime startUtc, DateTime endUtc}) days(
    tz.Location zone,
    DateTime from,
    DateTime to,
  ) {
    final after = DateTime.utc(to.year, to.month, to.day + 1);
    return (
      startUtc: DoseEngine.resolveSlot(
        zone,
        from.year,
        from.month,
        from.day,
        0,
        0,
      ),
      endUtc: DoseEngine.resolveSlot(
        zone,
        after.year,
        after.month,
        after.day,
        0,
        0,
      ),
    );
  }
}
