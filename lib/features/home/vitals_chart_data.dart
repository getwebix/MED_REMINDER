import '../../core/vitals/vital_models.dart';
import '../../core/vitals/vital_summary.dart';
import 'vitals_data.dart';

/// The numbers behind the Vitals Chart screen: chart points, the window of a
/// range, averages, the latest reading and the plain facts for the trend text.
/// The words are chosen by the screen, in the app language.
enum VitalChartRange { days7, days30, days90, days365 }

class VitalChartReading {
  const VitalChartReading({
    required this.recordedAt,
    required this.primaryValue,
    this.secondaryValue,
    this.pulse,
  });

  final DateTime recordedAt;

  /// Blood pressure: systolic. Glucose: mg/dL. Weight: kg. Heart rate: bpm.
  final double primaryValue;

  /// Blood pressure only: diastolic.
  final double? secondaryValue;

  /// A pulse that came with a blood pressure reading (null = none was taken).
  final double? pulse;
}

class VitalReferenceRange {
  const VitalReferenceRange({required this.minimum, required this.maximum});

  final double minimum;
  final double maximum;
}

/// How a reading compares with the usual ranges.
enum VitalChartStatus { normal, elevated, review, recorded }

/// What the trend card says about the change over the window.
enum VitalTrendKind { notEnough, stable, up, down }

/// What the trend card says about the latest reading.
enum VitalDetailKind { notEnough, inRange, outOfRange, noRange }

class VitalsChartData {
  VitalsChartData._();

  static int daysFor(VitalChartRange range) {
    switch (range) {
      case VitalChartRange.days7:
        return 7;
      case VitalChartRange.days30:
        return 30;
      case VitalChartRange.days90:
        return 90;
      case VitalChartRange.days365:
        return 365;
    }
  }

  static String unitFor(VitalType type) {
    switch (type) {
      case VitalType.bloodPressure:
        return 'mmHg';
      case VitalType.bloodGlucose:
        return 'mg/dL';
      case VitalType.weight:
        return 'kg';
      case VitalType.heartRate:
        return 'bpm';
    }
  }

  /// The band drawn behind the line (null = none: a healthy weight depends
  /// on the person).
  static VitalReferenceRange? referenceRange(VitalType type) {
    switch (type) {
      case VitalType.bloodPressure:
        return const VitalReferenceRange(minimum: 90, maximum: 120);
      case VitalType.bloodGlucose:
        return const VitalReferenceRange(minimum: 70, maximum: 140);
      case VitalType.heartRate:
        return const VitalReferenceRange(minimum: 60, maximum: 100);
      case VitalType.weight:
        return null;
    }
  }

  /// Raw readings (any order) -> chart points, oldest first.
  static List<VitalChartReading> fromReadings(Iterable<VitalReading> readings) {
    final list = readings.toList()
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    return [
      for (final r in list)
        VitalChartReading(
          recordedAt: r.measuredAt,
          primaryValue: r.value,
          secondaryValue: r.value2,
          pulse: r.pulse,
        ),
    ];
  }

  /// Daily summaries -> one chart point per day (the day's average, drawn at
  /// local noon), oldest first. Used for the long (365 day) range so the chart
  /// reads at most one small document per day.
  static List<VitalChartReading> fromDaily(Iterable<VitalDaily> days) {
    final out = <VitalChartReading>[];
    for (final d in days) {
      final bounds = VitalAnalysis.dayBounds(d.dayKey);
      if (bounds == null) continue;
      out.add(
        VitalChartReading(
          recordedAt: bounds.start.add(const Duration(hours: 12)),
          primaryValue: d.avg,
          secondaryValue: d.avg2,
        ),
      );
    }
    out.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return out;
  }

  /// First moment (local midnight) of the window shown for [range], counting
  /// today as day 1: 7D = today and the 6 days before.
  static DateTime windowStart(VitalChartRange range, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(today.year, today.month, today.day - (daysFor(range) - 1));
  }

  /// Readings inside the window of [range] (anchored on [now], default today).
  static List<VitalChartReading> filteredHistory(
    List<VitalChartReading> history,
    VitalChartRange range, {
    DateTime? now,
  }) {
    final start = windowStart(range, now ?? DateTime.now());
    return [
      for (final r in history)
        if (!r.recordedAt.isBefore(start)) r,
    ];
  }

  static double averagePrimary(List<VitalChartReading> readings) {
    if (readings.isEmpty) return 0;
    final total = readings.fold<double>(0, (sum, r) => sum + r.primaryValue);
    return total / readings.length;
  }

  static double? averageSecondary(List<VitalChartReading> readings) {
    final values = readings
        .map((reading) => reading.secondaryValue)
        .whereType<double>()
        .toList();
    if (values.isEmpty) return null;
    return values.fold<double>(0, (sum, value) => sum + value) / values.length;
  }

  static VitalChartReading? latest(List<VitalChartReading> readings) {
    if (readings.isEmpty) return null;
    return readings.last;
  }

  /// The average as text ("—" when there are no readings).
  static String averageLabel(VitalType type, List<VitalChartReading> readings) {
    if (readings.isEmpty) return '—';

    final primary = averagePrimary(readings);
    if (type == VitalType.bloodPressure) {
      final secondary = averageSecondary(readings) ?? 0;
      return '${primary.round()}/${secondary.round()}';
    }
    if (type == VitalType.weight) return primary.toStringAsFixed(1);
    return primary.round().toString();
  }

  static String readingValue(VitalType type, VitalChartReading reading) {
    if (type == VitalType.bloodPressure) {
      final secondary = reading.secondaryValue?.round() ?? 0;
      return '${reading.primaryValue.round()}/$secondary';
    }
    if (type == VitalType.weight) {
      return reading.primaryValue.toStringAsFixed(1);
    }
    return reading.primaryValue.round().toString();
  }

  static VitalChartStatus statusFor(VitalType type, VitalChartReading reading) {
    switch (type) {
      case VitalType.bloodPressure:
        final diastolic = reading.secondaryValue ?? 0;
        if (reading.primaryValue < 120 && diastolic < 80) {
          return VitalChartStatus.normal;
        }
        if (reading.primaryValue < 130 && diastolic < 80) {
          return VitalChartStatus.elevated;
        }
        return VitalChartStatus.review;

      case VitalType.bloodGlucose:
        return _inBand(reading.primaryValue, 70, 140);

      case VitalType.weight:
        return VitalChartStatus.recorded;

      case VitalType.heartRate:
        return _inBand(reading.primaryValue, 60, 100);
    }
  }

  static VitalChartStatus _inBand(double value, double low, double high) {
    return value >= low && value <= high
        ? VitalChartStatus.normal
        : VitalChartStatus.review;
  }

  /// How much the line must move, first point to last, to count as a change
  /// (1 kg for weight, 3 for the others).
  static double changeThreshold(VitalType type) {
    return type == VitalType.weight ? 1 : 3;
  }

  static VitalTrendKind trendKind(
    VitalType type,
    List<VitalChartReading> readings,
  ) {
    if (readings.length < 2) return VitalTrendKind.notEnough;

    final change = readings.last.primaryValue - readings.first.primaryValue;
    if (change.abs() < changeThreshold(type)) return VitalTrendKind.stable;
    return change > 0 ? VitalTrendKind.up : VitalTrendKind.down;
  }

  static VitalDetailKind detailKind(
    VitalType type,
    List<VitalChartReading> readings,
  ) {
    if (readings.length < 2) return VitalDetailKind.notEnough;

    final reference = referenceRange(type);
    if (reference == null) return VitalDetailKind.noRange;

    final value = readings.last.primaryValue;
    return value >= reference.minimum && value <= reference.maximum
        ? VitalDetailKind.inRange
        : VitalDetailKind.outOfRange;
  }
}
