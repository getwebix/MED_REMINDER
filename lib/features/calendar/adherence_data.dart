/// Which stretch of days the Adherence Detail screen shows.
enum AdherenceRange { sevenDays, thirtyDays, ninetyDays, custom }

/// Two days, the first and the last of a range (both included).
class DateTimeRangeValue {
  const DateTimeRangeValue({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class AdherenceData {
  AdherenceData._();

  /// The goal drawn on the progress ring. It is the app's default target, not
  /// a value taken from the person's data.
  static const int goalPercent = 80;

  /// The first day of the range that ends on [endDate].
  static DateTime rangeStart({
    required AdherenceRange range,
    required DateTime endDate,
    DateTimeRangeValue? customRange,
  }) {
    switch (range) {
      case AdherenceRange.sevenDays:
        return DateTime(endDate.year, endDate.month, endDate.day - 6);

      case AdherenceRange.thirtyDays:
        return DateTime(endDate.year, endDate.month, endDate.day - 29);

      case AdherenceRange.ninetyDays:
        return DateTime(endDate.year, endDate.month, endDate.day - 89);

      case AdherenceRange.custom:
        return customRange?.start ?? endDate;
    }
  }

  /// The run of days just before [start] that is as long as [start] to [end]
  /// (both included): what a period is compared with.
  static ({DateTime start, DateTime end}) previousPeriod(
    DateTime start,
    DateTime end,
  ) {
    final days =
        DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
    final previousEnd = DateTime(start.year, start.month, start.day - 1);
    final previousStart = DateTime(
      previousEnd.year,
      previousEnd.month,
      previousEnd.day - (days - 1),
    );
    return (start: previousStart, end: previousEnd);
  }
}
