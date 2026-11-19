import 'inventory_data.dart';

/// ============================================================
/// REFILL ALERT DETAIL DATA
///
/// What the Refill Alert Detail screen shows about the medicine's stock:
/// name, count, days left, progress and the day the supply runs out. All of
/// it comes from the [InventoryItem]; nothing is typed in here.
/// ============================================================

/// The pharmacy shown on the refill screen (the one that supplies the
/// medicine, else the primary one).
class RefillPharmacyInfo {
  const RefillPharmacyInfo({
    required this.id,
    required this.name,
    this.openStatus,
    this.phoneNumber,
  });

  /// Null when the pharmacy has no opening hours: nothing is guessed.
  final String? openStatus;

  final String id;
  final String name;
  final String? phoneNumber;
}

class RefillAlertDetailData {
  const RefillAlertDetailData({
    required this.inventoryItem,
    required this.referenceDate,
  });

  final InventoryItem inventoryItem;

  /// Dummy/frontend phase mein screen open hone ki date.
  ///
  /// TODO Backend:
  /// Server/client normalized current date ya inventory snapshot
  /// timestamp use karna hai.
  final DateTime referenceDate;

  // ============================================================
  // MEDICATION
  // ============================================================

  String get medicineDisplayName {
    return inventoryItem.displayName;
  }

  String get remainingCount {
    return '${inventoryItem.remainingQuantity}';
  }

  String get remainingUnit {
    return _pluralizedUnit(
      inventoryItem.remainingQuantity,
      inventoryItem.unitLabel,
    );
  }

  int get estimatedDaysRemaining {
    return inventoryItem.estimatedDaysRemaining;
  }

  double get supplyProgress {
    return inventoryItem.supplyProgress;
  }

  bool get isLowStock {
    return inventoryItem.isLowStock;
  }

  /// Whether days left / run-out day can be worked out.
  bool get hasSupplyEstimate => inventoryItem.hasSupplyEstimate;

  String get supplyStatusLabel {
    if (isLowStock) {
      return 'Running low on supply';
    }

    return 'Supply available';
  }

  String get medicineImageAsset {
    return inventoryItem.medicineImageAsset;
  }

  // ============================================================
  // RUN-OUT DATE
  // ============================================================

  DateTime get estimatedRunOutDate {
    return DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    ).add(Duration(days: estimatedDaysRemaining));
  }

  String get estimatedRunOutDateLabel {
    final date = estimatedRunOutDate;

    return '${_weekdayName(date.weekday)}, '
        '${date.day} ${_monthName(date.month)} ${date.year}';
  }

  // ============================================================
  // HELPERS
  // ============================================================

  String _pluralizedUnit(int quantity, String source) {
    if (quantity == 1) {
      return source;
    }

    switch (source.toLowerCase()) {
      case 'tablet':
        return 'tablets';

      case 'capsule':
        return 'capsules';

      case 'bottle':
        return 'bottles';

      case 'dose':
        return 'doses';

      default:
        return '${source}s';
    }
  }

  String _weekdayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';

      case DateTime.tuesday:
        return 'Tue';

      case DateTime.wednesday:
        return 'Wed';

      case DateTime.thursday:
        return 'Thu';

      case DateTime.friday:
        return 'Fri';

      case DateTime.saturday:
        return 'Sat';

      case DateTime.sunday:
        return 'Sun';

      default:
        return '';
    }
  }

  String _monthName(int month) {
    switch (month) {
      case DateTime.january:
        return 'January';

      case DateTime.february:
        return 'February';

      case DateTime.march:
        return 'March';

      case DateTime.april:
        return 'April';

      case DateTime.may:
        return 'May';

      case DateTime.june:
        return 'June';

      case DateTime.july:
        return 'July';

      case DateTime.august:
        return 'August';

      case DateTime.september:
        return 'September';

      case DateTime.october:
        return 'October';

      case DateTime.november:
        return 'November';

      case DateTime.december:
        return 'December';

      default:
        return '';
    }
  }

  // ============================================================
  // FACTORY
  // ============================================================

  factory RefillAlertDetailData.fromInventoryItem(InventoryItem item) {
    return RefillAlertDetailData(
      inventoryItem: item,
      referenceDate: DateTime.now(),
    );
  }
}
