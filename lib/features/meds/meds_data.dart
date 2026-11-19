import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';

/// ============================================================
/// MEDS DEMO DATA
///
/// NOT real user data. This sample list (Metformin, Amlodipine, ...) is still
/// read by `InventoryData` (Inventory / Pharmacy screens), which have not been
/// moved to the real inventory repository yet. The Meds list itself reads
/// Firestore through `MedicationRepository`. Delete this file together with
/// `InventoryData` when those screens use real data.
/// ============================================================

// `MedicineType` lives in one place for the whole app; it is re-exported so
// the files that import this one keep working.
export '../../core/medicine_type.dart';

/// Ek medicine ki poori info
class Medicine {
  Medicine({
    required this.name,
    required this.dose,
    required this.type,
    required this.frequency,
    required this.nextDose,
    required this.supplyDaysLeft,
    this.isLowStock = false,
    this.courseDay,
    this.courseTotalDays,
    this.isArchived = false,
  });

  final String name;
  final String dose;
  final MedicineType type;
  final String frequency; // "2x daily"
  final String nextDose; // "8:30 AM"

  /// Kitne din ki supply bachi (regular medicines)
  final int supplyDaysLeft;
  final bool isLowStock;

  /// Course wali dawai (Amoxicillin jaisi) — din 4 of 10
  final int? courseDay;
  final int? courseTotalDays;
  final bool isArchived;

  /// Backend: Medicine.fromJson(json)

  // ================= COMPUTED — logic data mein, UI mein nahi! =================

  /// Course dawai hai? (Amoxicillin type — kisi din khatam hoti hai)
  bool get isCourse => courseDay != null && courseTotalDays != null;

  /// Display label — "Day 4 of 10" ya "5 days left" (localized).
  String supplyLabel(AppLocalizations l10n) {
    if (isCourse) return l10n.medsDayOf(courseDay!, courseTotalDays!);
    return l10n.medsDaysLeft(supplyDaysLeft);
  }

  /// Progress bar value — 0.0 to 1.0
  /// Low stock → kam | Course → kitna complete | Normal → supply ratio
  double get progressValue {
    if (isCourse) return courseDay! / courseTotalDays!;
    if (isLowStock) return 0.10;
    // Supply 0-60 din scale par
    return (supplyDaysLeft / 60).clamp(0.1, 1.0);
  }

  /// Low stock warning chip (Inventory badge ke liye)
  static int lowStockCount(List<Medicine> meds) => meds
      .where((m) => m.isLowStock || (m.isCourse && m.supplyDaysLeft <= 5))
      .length;
}

/// ============================================================
/// DATA PROVIDER — abhi dummy, backend Firebase
/// ============================================================
class MedsData {
  /// Backend: medicines collection from Firestore
  static List<Medicine> medicines() => [
    Medicine(
      name: 'Metformin',
      dose: '500mg',
      type: MedicineType.tablet,
      frequency: '2x daily',
      nextDose: '8:30 AM',
      supplyDaysLeft: 5,
      isLowStock: true,
    ),
    Medicine(
      name: 'Amlodipine',
      dose: '5mg',
      type: MedicineType.tablet,
      frequency: '1x daily',
      nextDose: '7:00 AM',
      supplyDaysLeft: 28,
    ),
    Medicine(
      name: 'Vitamin D3 Drops',
      dose: '1000 IU',
      type: MedicineType.drops,
      frequency: '1x daily',
      nextDose: '8:00 PM',
      supplyDaysLeft: 43,
    ),
    Medicine(
      name: 'Amoxicillin',
      dose: '250mg',
      type: MedicineType.capsule,
      frequency: '3x daily',
      nextDose: '2:00 PM',
      supplyDaysLeft: 4,
      courseDay: 4,
      courseTotalDays: 10,
    ),
  ];
}
