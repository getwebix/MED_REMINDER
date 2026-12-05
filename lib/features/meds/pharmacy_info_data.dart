import '../../repositories/pharmacy_repository.dart';
import 'inventory_data.dart';

/// What the Pharmacy Details and Refill screens show about a pharmacy, built
/// from the real [Pharmacy] with [PharmacyInfoData.fromPharmacy]. Opening
/// hours are shown (and "open / closed" worked out) only when the pharmacy has
/// them; the add / edit form does not collect them yet, so a pharmacy never
/// shows a made-up status. The words are in the screens, not here.

class PharmacyOpeningHours {
  const PharmacyOpeningHours({
    required this.label,
    required this.openTime,
    required this.closeTime,
    this.isClosed = false,
  });

  /// As stored with the pharmacy, e.g. "Mon–Fri", "Saturday", "Sunday".
  final String label;
  final String openTime;
  final String closeTime;
  final bool isClosed;
}

class PharmacyInfoData {
  const PharmacyInfoData({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    required this.isPrimary,
    required this.openingHours,
    required this.linkedMedicationIds,
  });

  final String id;
  final String name;
  final String phone;

  /// Optional: null when none was saved.
  final String? address;

  final bool isPrimary;

  final List<PharmacyOpeningHours> openingHours;

  final List<String> linkedMedicationIds;

  /// Whether the pharmacy has opening hours at all.
  bool get hasOpeningHours => openingHours.isNotEmpty;

  /// Whether a phone number was saved.
  bool get hasPhone => phone.replaceAll(RegExp(r'[^0-9+]'), '').isNotEmpty;

  // ============================================================
  // LINKED MEDICATIONS
  // ============================================================

  List<InventoryItem> linkedInventoryItems(List<InventoryItem> inventoryItems) {
    return inventoryItems.where((item) {
      return linkedMedicationIds.contains(item.medicationId);
    }).toList();
  }

  // ============================================================
  // OPEN / CLOSED
  //
  // Worked out from the saved opening hours only. Time zones and holidays are
  // not known, so this is "open by the saved hours", at the phone's time.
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

  /// The closing time of today as saved (e.g. "9:00 PM") when the pharmacy is
  /// open now; null otherwise.
  String? closesAt(DateTime dateTime) {
    if (!isOpenAt(dateTime)) return null;
    return _scheduleForDate(dateTime)?.closeTime;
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
