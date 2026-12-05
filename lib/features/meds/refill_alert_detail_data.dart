import 'inventory_data.dart';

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

/// What the Refill Alert Detail screen works out from the stock of a medicine.
/// All of it comes from the [InventoryItem]; the words are in the screen.
class RefillAlertDetailData {
  const RefillAlertDetailData({
    required this.inventoryItem,
    required this.referenceDate,
  });

  final InventoryItem inventoryItem;

  /// The day the days left are counted from (today when the screen opens).
  final DateTime referenceDate;

  /// Whether days left and the run-out day can be worked out at all (the
  /// count and the daily use are known).
  bool get hasSupplyEstimate => inventoryItem.hasSupplyEstimate;

  /// The day the supply is estimated to run out; null when it cannot be
  /// worked out (nothing is invented).
  DateTime? get estimatedRunOutDate {
    if (!hasSupplyEstimate) return null;
    return DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    ).add(Duration(days: inventoryItem.estimatedDaysRemaining));
  }

  factory RefillAlertDetailData.fromInventoryItem(
    InventoryItem item, {
    DateTime? now,
  }) {
    return RefillAlertDetailData(
      inventoryItem: item,
      referenceDate: now ?? DateTime.now(),
    );
  }
}
