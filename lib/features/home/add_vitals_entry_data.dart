import 'vitals_chart_data.dart';
import 'vitals_data.dart';

/// What the Log Vitals screen returns when a reading was saved.
class AddVitalsEntryResult {
  const AddVitalsEntryResult({
    required this.type,
    required this.recordedAt,
    required this.primaryValue,
    this.secondaryValue,
    this.pulse,
  });

  final VitalType type;
  final DateTime recordedAt;
  final double primaryValue;

  /// Blood pressure: the diastolic value.
  final double? secondaryValue;

  /// Blood pressure: the pulse taken with it.
  final int? pulse;
}

class AddVitalsEntryData {
  AddVitalsEntryData._();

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

  /// The usual range shown next to the field (null = none: a healthy weight
  /// depends on the person).
  static String? targetFor(VitalType type) {
    switch (type) {
      case VitalType.bloodPressure:
        return '<120/80';
      case VitalType.bloodGlucose:
        return '70–140 mg/dL';
      case VitalType.weight:
        return null;
      case VitalType.heartRate:
        return '60–100 bpm';
    }
  }

  /// How the value being typed compares with the usual ranges. Blood pressure
  /// needs both numbers to be called normal or elevated.
  static VitalChartStatus valueStatus(
    VitalType type,
    double primary, {
    double? secondary,
  }) {
    if (type == VitalType.bloodPressure && secondary == null) {
      return VitalChartStatus.review;
    }
    return VitalsChartData.statusFor(
      type,
      VitalChartReading(
        recordedAt: DateTime.now(),
        primaryValue: primary,
        secondaryValue: secondary,
      ),
    );
  }
}
