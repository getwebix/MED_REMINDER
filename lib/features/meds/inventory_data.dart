import '../../core/inventory/inventory_repository.dart' as record;
import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';

/// ============================================================
/// INVENTORY: what the Inventory, Pharmacy and Refill screens show.
///
/// [InventoryItem] is a read-only picture of one medicine's stock, built from
/// the real record the repository gives ([record.InventoryItem]) with
/// [InventoryItem.fromRecord]. Nothing here is sample data.
///
/// Days of supply are only estimated when it is known how many units a person
/// uses per day. When it is not known ([hasSupplyEstimate] is false) the
/// screens say so instead of showing "~0 days" or a made-up LOW / OK.
/// ============================================================

enum InventoryStatus { low, ok }

/// Unit id (e.g. 'tablet') as a count in the user's language.
String inventoryUnitLabel(AppLocalizations l10n, int count, String unitId) {
  switch (unitId.toLowerCase()) {
    case 'tablet':
      return l10n.medsUnitTablet(count);

    case 'capsule':
      return l10n.medsUnitCapsule(count);

    case 'bottle':
      return l10n.medsUnitBottle(count);

    case 'dose':
      return l10n.medsUnitDose(count);

    default:
      return count == 1 ? unitId : '${unitId}s';
  }
}

/// The unit a medicine is counted in, from its form.
String inventoryUnitFor(MedicineType type) {
  return switch (type) {
    MedicineType.tablet => 'tablet',
    MedicineType.capsule => 'capsule',
    MedicineType.liquid => 'dose',
    MedicineType.drops => 'bottle',
    MedicineType.injection => 'dose',
  };
}

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.medicationId,
    required this.medicineName,
    required this.strength,
    required this.medicineType,
    required this.remainingQuantity,
    required this.packageQuantity,
    required this.unitsPerDay,
    required this.unitLabel,
    this.lowStockThresholdDays = 7,
    this.lastAdjustedAt,
    this.countKnown = true,
  });

  /// Builds the view from the repository's [stock] record.
  ///
  /// [estimatedUnitsPerDay] (from the medication's schedule) is used when the
  /// record has no explicit units per day. A missing package size becomes a
  /// 30-day supply, so the bar means "how much of a month is left".
  factory InventoryItem.fromRecord(
    record.InventoryItem stock, {
    double? estimatedUnitsPerDay,
  }) {
    final type = medicineTypeFromForm(stock.medicineType);
    final perDay = (stock.unitsPerDay != null && stock.unitsPerDay! > 0)
        ? stock.unitsPerDay!.toDouble()
        : (estimatedUnitsPerDay ?? 0);

    final package =
        (stock.packageQuantity != null && stock.packageQuantity! > 0)
        ? stock.packageQuantity!
        : (perDay > 0 ? (perDay * 30).ceil() : stock.remainingQuantity);

    final unit = (stock.unitLabel != null && stock.unitLabel!.trim().isNotEmpty)
        ? stock.unitLabel!.trim()
        : inventoryUnitFor(type);

    return InventoryItem(
      id: stock.id,
      medicationId: stock.medicationId,
      medicineName: stock.medicineName,
      strength: stock.strength,
      medicineType: type,
      remainingQuantity: stock.remainingQuantity,
      packageQuantity: package,
      unitsPerDay: perDay,
      unitLabel: unit,
      lowStockThresholdDays: stock.lowStockThresholdDays,
      lastAdjustedAt: stock.lastAdjustedAt,
      countKnown: stock.countKnown,
    );
  }

  final String id;
  final String medicationId;

  final String medicineName;
  final String strength;

  final MedicineType medicineType;

  final int remainingQuantity;

  /// The full package, or a 30-day supply when the package is not known.
  final int packageQuantity;

  /// Units used per day; 0 when it is not known.
  final double unitsPerDay;

  final String unitLabel;

  final int lowStockThresholdDays;

  final DateTime? lastAdjustedAt;

  /// False when no count was ever recorded: the screens say "not set" instead
  /// of showing 0 and a made-up LOW.
  final bool countKnown;

  // ============================================================
  // COMPUTED VALUES
  // ============================================================

  String get displayName {
    if (strength.trim().isEmpty) {
      return medicineName;
    }

    return '$medicineName $strength';
  }

  /// Whether "days left" can be worked out (units per day is known).
  bool get hasSupplyEstimate => countKnown && unitsPerDay > 0;

  int get estimatedDaysRemaining {
    if (!hasSupplyEstimate) {
      return 0;
    }

    return (remainingQuantity / unitsPerDay).floor();
  }

  /// Low when the supply will run out within the alert window; when the daily
  /// use is not known, only an empty stock counts as low.
  InventoryStatus get status {
    // Nothing was ever counted: neither low nor fine.
    if (!countKnown) return InventoryStatus.ok;

    final low = hasSupplyEstimate
        ? estimatedDaysRemaining <= lowStockThresholdDays
        : remainingQuantity <= 0;

    return low ? InventoryStatus.low : InventoryStatus.ok;
  }

  bool get isLowStock {
    return status == InventoryStatus.low;
  }

  double get supplyProgress {
    if (!countKnown || packageQuantity <= 0) {
      return 0;
    }

    return (remainingQuantity / packageQuantity).clamp(0.0, 1.0);
  }

  /// "{qty} {unit} · ~{days} days", or just "{qty} {unit}" when the days
  /// cannot be worked out.
  String supplyLabelFor(AppLocalizations l10n) {
    if (!countKnown) return l10n.inventoryCountNotSet;

    final unit = inventoryUnitLabel(l10n, remainingQuantity, unitLabel);

    if (!hasSupplyEstimate) {
      return '$remainingQuantity $unit';
    }

    return '$remainingQuantity $unit · '
        '${l10n.inventorySupplyDays(estimatedDaysRemaining)}';
  }

  /// The photo of this kind of medicine (same as the Meds list).
  String get medicineImageAsset => medicineType.imageAsset;
}

/// Counts for the Inventory summary.
class InventoryData {
  InventoryData._();

  static int lowStockCount(List<InventoryItem> items) {
    return items.where((item) => item.isLowStock).length;
  }

  static int okCount(List<InventoryItem> items) {
    return items.where((item) => item.countKnown && !item.isLowStock).length;
  }
}
