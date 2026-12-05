import 'package:cloud_firestore/cloud_firestore.dart';

import '../../repositories/pharmacy_repository.dart';
import 'add_edit_pharmacy_data.dart';

/// Where the Pharmacy screens get the person's pharmacies from, and where a
/// new or changed pharmacy is saved. A seam so the screens test without
/// Firebase.
abstract class PharmacySource {
  /// The pharmacies of [profileId], live.
  Stream<List<Pharmacy>> watch(String profileId);

  /// Saves the pharmacy of [result]: adds it, or changes the one named by
  /// [AddEditPharmacyResult.pharmacyId]. The first pharmacy added becomes the
  /// primary one; a later one becomes primary when the result says so.
  Future<void> save(String profileId, AddEditPharmacyResult result);
}

/// The pharmacy to show: the one asked for, else the primary one, else the
/// first. Null when there are none.
Pharmacy? pickPharmacy(List<Pharmacy> pharmacies, {String? id}) {
  if (pharmacies.isEmpty) return null;
  if (id != null) {
    for (final p in pharmacies) {
      if (p.id == id) return p;
    }
  }
  for (final p in pharmacies) {
    if (p.isPrimary) return p;
  }
  return pharmacies.first;
}

/// The pharmacy that supplies [medicationId]: one that lists it, else the
/// primary one. Null when there are none.
Pharmacy? pharmacyForMedication(
  List<Pharmacy> pharmacies,
  String medicationId,
) {
  for (final p in pharmacies) {
    if (p.linkedMedicationIds.contains(medicationId)) return p;
  }
  return pickPharmacy(pharmacies);
}

/// The real source: Firestore through [PharmacyRepository].
class FirebasePharmacySource implements PharmacySource {
  FirebasePharmacySource({PharmacyRepository? repository})
    : _repository = repository ?? PharmacyRepository.instance;

  final PharmacyRepository _repository;

  @override
  Stream<List<Pharmacy>> watch(String profileId) =>
      _repository.watchPharmacies(profileId);

  @override
  Future<void> save(String profileId, AddEditPharmacyResult result) async {
    final id = result.pharmacyId;

    if (id != null) {
      await _repository.updatePharmacy(profileId, id, {
        'name': result.name,
        'phone': result.phone,
        'address': result.address,
        'linkedMedicationIds': result.linkedMedicationIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // Only one pharmacy is primary: choosing this one clears the others.
      if (result.isPrimary) {
        await _repository.setPrimaryPharmacy(profileId, id, '');
      }
      return;
    }

    final existing = await _repository.getPharmacies(profileId);
    final newId = await _repository.createPharmacy(
      profileId,
      Pharmacy(
        id: '',
        memberId: profileId,
        name: result.name,
        phone: result.phone,
        address: result.address,
        // The first pharmacy is always the primary one.
        isPrimary: existing.isEmpty,
        linkedMedicationIds: result.linkedMedicationIds,
      ),
    );
    if (existing.isNotEmpty && result.isPrimary) {
      await _repository.setPrimaryPharmacy(profileId, newId, '');
    }
  }
}
