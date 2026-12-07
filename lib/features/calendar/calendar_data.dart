import '../../core/medicine_type.dart';
import '../../models/dose.dart';

enum DoseHistoryStatus { taken, missed, pending, upcoming }

enum DayAdherenceStatus { taken, partial, missed, none }

/// ============================================================
/// SINGLE DOSE HISTORY
/// ============================================================
class DoseHistoryItem {
  const DoseHistoryItem({
    required this.id,
    required this.medicineName,
    required this.strength,
    required this.subtitle,
    required this.time,
    required this.status,
    required this.medicineType,
    this.missedReason,
    this.reasonCode,
  });

  final String id;
  final String medicineName;
  final String strength;
  final String subtitle;
  final String time;
  final DoseHistoryStatus status;

  /// The kind of medicine, or null while it is not known.
  final MedicineType? medicineType;

  /// The saved text of a missed dose's reason (what was typed).
  final String? missedReason;

  /// The saved reason code of a missed dose, if any.
  final MissedDoseReason? reasonCode;

  /// A reason is already saved (a code, a text, or both).
  bool get hasReason =>
      reasonCode != null || (missedReason != null && missedReason!.isNotEmpty);

  String get displayName {
    if (strength.trim().isEmpty) {
      return medicineName;
    }

    return '$medicineName $strength';
  }

  /// Picks the icon when there is no photo.
}

/// ============================================================
/// CALENDAR DATA PROVIDER
/// ============================================================
class CalendarData {
  CalendarData._();

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static bool isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}
