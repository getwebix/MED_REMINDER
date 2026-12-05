import '../../l10n/app_localizations.dart';
import 'inventory_data.dart';

/// Why a stock count changes. Saved with the change (the stock rules accept up
/// to 40 characters), so these are short codes, not free text.
class InventoryReason {
  InventoryReason._();

  static const String refill = 'refill';
  static const String correction = 'manual_adjustment';
  static const String lostOrDamaged = 'lost_or_damaged';
}

/// What the Adjust Count sheet returns when the person saves.
class AdjustInventoryCountResult {
  const AdjustInventoryCountResult({
    required this.medicationId,
    required this.remainingQuantity,
    this.reason = InventoryReason.correction,
  });

  final String medicationId;
  final int remainingQuantity;

  /// One of the [InventoryReason] codes.
  final String reason;
}

/// A quick way to fill in the count in the Adjust Count sheet.
class InventoryCountQuickOption {
  const InventoryCountQuickOption({
    required this.label,
    required this.quantity,
    this.isRefill = false,
  });

  final String label;
  final int quantity;

  /// Choosing it also means the stock was refilled.
  final bool isRefill;
}

class AdjustInventoryCountData {
  AdjustInventoryCountData._();

  /// The normal package quantity, as after a refill.
  static InventoryCountQuickOption refillOption(
    AppLocalizations l10n,
    InventoryItem item,
  ) {
    return InventoryCountQuickOption(
      label: l10n.inventoryAfterRefill(item.packageQuantity),
      quantity: item.packageQuantity,
      isRefill: true,
    );
  }

  /// A second quick option: the full bottle for bottles, half a package for
  /// tablets, capsules and doses.
  static InventoryCountQuickOption secondaryOption(
    AppLocalizations l10n,
    InventoryItem item,
  ) {
    final normalizedUnit = item.unitLabel.toLowerCase();

    if (normalizedUnit == 'bottle') {
      return InventoryCountQuickOption(
        label: l10n.inventoryFullBottle(item.packageQuantity),
        quantity: item.packageQuantity,
        isRefill: true,
      );
    }

    final halfPackage = (item.packageQuantity / 2).round();

    return InventoryCountQuickOption(
      label: l10n.inventoryHalfPack(halfPackage),
      quantity: halfPackage,
    );
  }
}
