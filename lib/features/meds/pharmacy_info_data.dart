import '../../repositories/pharmacy_repository.dart';
import 'inventory_data.dart';

/// ============================================================
/// PHARMACY INFO DATA
///
/// What the Pharmacy Details and Refill screens show about a pharmacy, built
/// from the real [Pharmacy] with [PharmacyInfoData.fromPharmacy]. Opening
/// hours are shown (and "open / closed" worked out) only when the pharmacy has
/// them; the add / edit form does not collect them yet, so a pharmacy never
/// shows a made-up status.
/// ============================================================

class PharmacyOpeningHours {
  const PharmacyOpeningHours({
    required this.label,
    required this.openTime,
    required this.closeTime,
    this.isClosed = false,
  });

  final String label;
  final String openTime;
  final String closeTime;
  final bool isClosed;

  String get hoursLabel {
    if (isClosed) {
      return 'Closed';
    }

    return '$openTime – $closeTime';
  }
}

class PharmacyInfoData {
  const PharmacyInfoData({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    this.distanceLabel,
    this.landmark,
    required this.isPrimary,
    required this.openingHours,
    required this.linkedMedicationIds,
  });

  final String id;
  final String name;
  final String phone;

  /// Address optional requirement hai.
  final String? address;

  final String? distanceLabel;
  final String? landmark;

  final bool isPrimary;

  final List<PharmacyOpeningHours> openingHours;

  final List<String> linkedMedicationIds;

  /// Whether the pharmacy has opening hours at all.
  bool get hasOpeningHours => openingHours.isNotEmpty;

  // ============================================================
  // LINKED MEDICATIONS
  // ============================================================

  List<InventoryItem> linkedInventoryItems(List<InventoryItem> inventoryItems) {
    return inventoryItems.where((item) {
      return linkedMedicationIds.contains(item.medicationId);
    }).toList();
  }

  int linkedPrescriptionCount(List<InventoryItem> inventoryItems) {
    return linkedInventoryItems(inventoryItems).length;
  }

  // ============================================================
  // OPEN / CLOSED
  //
  // Current dummy implementation display schedule se status
  // calculate karti hai.
  //
  // TODO Backend:
  // Pharmacy timezone + holiday/special opening hours ko support
  // karna hai.
  // ============================================================

  bool isOpenAt(DateTime dateTime) {
    final schedule = _scheduleForDate(dateTime);

    if (schedule == null || schedule.isClosed) {
      return false;
    }

    final openMinutes = _timeToMinutes(schedule.openTime);

    final closeMinutes = _timeToMinutes(schedule.closeTime);

    if (openMinutes == null || closeMinutes == null) {
      return false;
    }

    final currentMinutes = (dateTime.hour * 60) + dateTime.minute;

    return currentMinutes >= openMinutes && currentMinutes < closeMinutes;
  }

  String openStatus(DateTime dateTime) {
    if (isOpenAt(dateTime)) {
      final today = _scheduleForDate(dateTime);

      if (today != null) {
        return 'Open until ${today.closeTime}';
      }

      return 'Open now';
    }

    return 'Closed';
  }

  PharmacyOpeningHours? _scheduleForDate(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
      case DateTime.tuesday:
      case DateTime.wednesday:
      case DateTime.thursday:
      case DateTime.friday:
        return _findSchedule('Mon–Fri');

      case DateTime.saturday:
        return _findSchedule('Saturday');

      case DateTime.sunday:
        return _findSchedule('Sunday');

      default:
        return null;
    }
  }

  PharmacyOpeningHours? _findSchedule(String label) {
    for (final schedule in openingHours) {
      if (schedule.label == label) {
        return schedule;
      }
    }

    return null;
  }

  int? _timeToMinutes(String source) {
    final normalized = source.trim().toUpperCase().replaceAll(' ', '');

    final match = RegExp(r'^(\d{1,2}):(\d{2})(AM|PM)$').firstMatch(normalized);

    if (match == null) {
      return null;
    }

    var hour = int.tryParse(match.group(1) ?? '');

    final minute = int.tryParse(match.group(2) ?? '');

    final period = match.group(3);

    if (hour == null || minute == null) {
      return null;
    }

    if (period == 'PM' && hour != 12) {
      hour += 12;
    }

    if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return (hour * 60) + minute;
  }

  // ============================================================
  // FROM THE REAL PHARMACY
  // ============================================================

  factory PharmacyInfoData.fromPharmacy(Pharmacy pharmacy) {
    final hours = <PharmacyOpeningHours>[];

    for (final h in pharmacy.openingHours ?? const <Map<String, dynamic>>[]) {
      final label = (h['label'] as String?)?.trim() ?? '';
      if (label.isEmpty) continue;
      hours.add(
        PharmacyOpeningHours(
          label: label,
          openTime: (h['openTime'] as String?) ?? '',
          closeTime: (h['closeTime'] as String?) ?? '',
          isClosed: (h['isClosed'] as bool?) ?? false,
        ),
      );
    }

    final address = pharmacy.address?.trim();

    return PharmacyInfoData(
      id: pharmacy.id,
      name: pharmacy.name,
      phone: pharmacy.phone,
      address: (address == null || address.isEmpty) ? null : address,
      isPrimary: pharmacy.isPrimary,
      openingHours: hours,
      linkedMedicationIds: pharmacy.linkedMedicationIds,
    );
  }
}
