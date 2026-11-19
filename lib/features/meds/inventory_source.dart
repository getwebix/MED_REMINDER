import 'dart:async';

import '../../core/inventory/inventory_repository.dart' as record;
import '../../core/inventory/units_per_day.dart';
import '../../models/medication.dart';
import '../../repositories/firebase_inventory_repository.dart';
import '../../repositories/medication_repository.dart';
import 'inventory_data.dart';

/// Where the Inventory, Pharmacy and Refill screens get their stock from, and
/// where a corrected count goes. A seam so the screens test without Firebase.
abstract class InventorySource {
  /// The stock of every active medicine of [profileId], live.
  Stream<List<InventoryItem>> watch(String profileId);

  /// Sets the count of [item] to [newQuantity]: the change is saved with a
  /// record of who changed it and why, never as a silent overwrite.
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  });
}

/// Joins stock records with the medications they belong to: the medication's
/// schedule gives "units per day" when the stock has none. Sorted by name.
List<InventoryItem> combineInventory(
  List<record.InventoryItem> stock,
  List<Medication> medications,
) {
  final byId = {for (final m in medications) m.id: m};

  final items = stock.map((s) {
    final med = byId[s.medicationId];
    return InventoryItem.fromRecord(
      s,
      estimatedUnitsPerDay: med == null ? null : UnitsPerDay.estimate(med),
    );
  }).toList();

  items.sort(
    (a, b) =>
        a.medicineName.toLowerCase().compareTo(b.medicineName.toLowerCase()),
  );
  return items;
}

/// The real source: Firestore through the inventory and medication
/// repositories.
class FirebaseInventorySource implements InventorySource {
  FirebaseInventorySource({
    record.InventoryRepository? inventory,
    Stream<List<Medication>> Function(String profileId)? medications,
  }) : _inventory = inventory ?? FirebaseInventoryRepository.instance,
       _medications =
           medications ??
           ((id) => MedicationRepository.instance.watchActiveMedications(id));

  final record.InventoryRepository _inventory;
  final Stream<List<Medication>> Function(String profileId) _medications;

  @override
  Stream<List<InventoryItem>> watch(String profileId) {
    late final StreamController<List<InventoryItem>> controller;
    StreamSubscription<List<record.InventoryItem>>? stockSub;
    StreamSubscription<List<Medication>>? medSub;

    List<record.InventoryItem>? stock;
    var meds = <Medication>[];

    void emit() {
      final s = stock;
      if (s == null || controller.isClosed) return;
      controller.add(combineInventory(s, meds));
    }

    controller = StreamController<List<InventoryItem>>(
      onListen: () {
        stockSub = _inventory.watchInventory(profileId).listen((s) {
          stock = s;
          emit();
        }, onError: controller.addError);
        // Without the schedule the list still works; only the day estimate is
        // missing for stock that has no units per day.
        medSub = _medications(profileId).listen((m) {
          meds = m;
          emit();
        }, onError: (_) {});
      },
      onCancel: () async {
        await stockSub?.cancel();
        await medSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) {
    return _inventory.adjustQuantity(
      memberId: profileId,
      medicationId: item.medicationId,
      delta: newQuantity - item.remainingQuantity,
      reason: reason,
    );
  }
}
