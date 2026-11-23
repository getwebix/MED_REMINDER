import 'package:flutter/material.dart';

import '../../core/vitals/vital_input.dart';
import '../../core/vitals/vital_models.dart';
import '../../core/vitals/vital_summary.dart';
import '../../core/vitals/vital_types.dart';

/// The four vitals the app tracks, as the Vitals screens know them
/// ([VitalKind] is the same four for storage).
enum VitalType { bloodPressure, bloodGlucose, weight, heartRate }

enum VitalTrend { up, down, stable }

/// The small line under a list card; the screen turns it into words.
enum VitalDetailLine {
  target,
  reference,
  resting,
  firstReading,
  noChange,
  weightChange,
}

/// One card of the Vitals List: the newest reading of one vital.
class VitalMetric {
  const VitalMetric({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.recordedAt,
    required this.trend,
    required this.history,
    required this.detail,
    this.changeText,
  });

  final String id;
  final VitalType type;

  /// "128/82", "95", "72.4", "74".
  final String value;

  final String unit;
  final DateTime recordedAt;
  final VitalTrend trend;

  /// The recent values, oldest first, for the small line (systolic for blood
  /// pressure).
  final List<double> history;

  final VitalDetailLine detail;

  /// With [VitalDetailLine.weightChange]: the signed change, "+0.6" / "-0.4".
  final String? changeText;

  IconData get icon {
    switch (type) {
      case VitalType.bloodPressure:
        return Icons.monitor_heart_rounded;
      case VitalType.bloodGlucose:
        return Icons.water_drop_rounded;
      case VitalType.weight:
        return Icons.monitor_weight_outlined;
      case VitalType.heartRate:
        return Icons.favorite_rounded;
    }
  }

  IconData get trendIcon {
    switch (trend) {
      case VitalTrend.up:
        return Icons.north_east_rounded;
      case VitalTrend.down:
        return Icons.south_east_rounded;
      case VitalTrend.stable:
        return Icons.east_rounded;
    }
  }
}

class VitalsData {
  VitalsData._();

  static VitalType typeOf(VitalKind kind) {
    switch (kind) {
      case VitalKind.bloodPressure:
        return VitalType.bloodPressure;
      case VitalKind.glucose:
        return VitalType.bloodGlucose;
      case VitalKind.weight:
        return VitalType.weight;
      case VitalKind.heartRate:
        return VitalType.heartRate;
    }
  }

  static VitalKind kindOf(VitalType type) {
    switch (type) {
      case VitalType.bloodPressure:
        return VitalKind.bloodPressure;
      case VitalType.bloodGlucose:
        return VitalKind.glucose;
      case VitalType.weight:
        return VitalKind.weight;
      case VitalType.heartRate:
        return VitalKind.heartRate;
    }
  }

  static VitalTrend _trendOf(VitalTrendDirection d) {
    switch (d) {
      case VitalTrendDirection.up:
        return VitalTrend.up;
      case VitalTrendDirection.down:
        return VitalTrend.down;
      case VitalTrendDirection.stable:
        return VitalTrend.stable;
    }
  }

  /// How many recent readings feed a card's small line and trend.
  static const int sparklineReadings = 10;

  /// One card per kind that has readings, in a fixed order. [newestFirst]
  /// holds each kind's latest readings, newest first (as the repository
  /// returns them). Kinds without readings get no card.
  static List<VitalMetric> fromReadings(
    Map<VitalKind, List<VitalReading>> newestFirst,
  ) {
    final out = <VitalMetric>[];

    for (final kind in VitalKind.values) {
      final recent = newestFirst[kind];
      if (recent == null || recent.isEmpty) continue;

      final window = recent.take(sparklineReadings).toList();
      final chronological = window.reversed.toList();
      final latest = window.first;

      final value = kind == VitalKind.bloodPressure && latest.value2 != null
          ? '${VitalInput.formatNumber(latest.value)}/'
                '${VitalInput.formatNumber(latest.value2!)}'
          : VitalInput.formatNumber(latest.value);
      final (detail, change) = _detailFor(kind, window);

      out.add(
        VitalMetric(
          id: 'vital_${kind.wireName}',
          type: typeOf(kind),
          value: value,
          unit: latest.unit,
          recordedAt: latest.measuredAt,
          trend: _trendOf(
            VitalAnalysis.trend([for (final r in chronological) r.toPoint()]),
          ),
          history: [for (final r in chronological) r.value],
          detail: detail,
          changeText: change,
        ),
      );
    }
    return out;
  }

  /// The honest sub-line of a card: the reference for the kind, or for weight
  /// the real change since the last reading.
  static (VitalDetailLine, String?) _detailFor(
    VitalKind kind,
    List<VitalReading> newestFirst,
  ) {
    switch (kind) {
      case VitalKind.bloodPressure:
        return (VitalDetailLine.target, null);
      case VitalKind.glucose:
        return (VitalDetailLine.reference, null);
      case VitalKind.heartRate:
        return (VitalDetailLine.resting, null);
      case VitalKind.weight:
        if (newestFirst.length < 2) return (VitalDetailLine.firstReading, null);
        final change = newestFirst[0].value - newestFirst[1].value;
        if (change.abs() < 0.05) return (VitalDetailLine.noChange, null);
        final sign = change > 0 ? '+' : '-';
        final size = VitalInput.formatNumber(
          double.parse(change.abs().toStringAsFixed(1)),
        );
        return (VitalDetailLine.weightChange, '$sign$size');
    }
  }

  /// How many cards were last recorded today (local time).
  static int loggedToday(List<VitalMetric> metrics, {DateTime? now}) {
    final n = now ?? DateTime.now();
    return metrics.where((m) {
      final d = m.recordedAt.toLocal();
      return d.year == n.year && d.month == n.month && d.day == n.day;
    }).length;
  }

  static DateTime? latestUpdate(List<VitalMetric> metrics) {
    if (metrics.isEmpty) return null;
    var latest = metrics.first.recordedAt;
    for (final metric in metrics.skip(1)) {
      if (metric.recordedAt.isAfter(latest)) latest = metric.recordedAt;
    }
    return latest;
  }
}
