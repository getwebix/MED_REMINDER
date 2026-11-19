import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/dose_zone.dart';
import '../../models/medication.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/medication_repository.dart';

/// Where the Meds list gets the medications of a profile from. A seam so the
/// screen tests without Firebase.
abstract class MedsSource {
  /// The active medications of [profileId], live.
  Stream<List<Medication>> watchActive(String profileId);

  /// The archived (discontinued) medications of [profileId], live.
  Stream<List<Medication>> watchArchived(String profileId);

  /// The time zone of [profileId]: doses are at wall-clock times of THIS zone,
  /// so "next dose" must be worked out in it (the phone's zone when unknown).
  Future<tz.Location> zoneOf(String profileId);

  /// Discontinues a medicine: it is archived and its future doses are removed.
  Future<void> archive({
    required String profileId,
    required String medicationId,
    required String reason,
  });
}

/// The real source: Firestore through [MedicationRepository].
class FirebaseMedsSource implements MedsSource {
  FirebaseMedsSource({MedicationRepository? repository})
    : _repository = repository ?? MedicationRepository.instance;

  final MedicationRepository _repository;

  @override
  Stream<List<Medication>> watchActive(String profileId) =>
      _repository.watchActiveMedications(profileId);

  @override
  Stream<List<Medication>> watchArchived(String profileId) =>
      _repository.watchArchivedMedications(profileId);

  @override
  Future<void> archive({
    required String profileId,
    required String medicationId,
    required String reason,
  }) {
    return _repository.archiveMedication(
      profileId: profileId,
      medicationId: medicationId,
      reason: reason,
      archivedBy: AuthRepository.instance.currentUid ?? 'unknown',
    );
  }

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    String? name;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(profileId)
          .get()
          .timeout(const Duration(seconds: 4));
      name = doc.data()?['timezone'] as String?;
    } catch (_) {
      name = null; // unknown: the phone's zone
    }
    return DoseZone.forProfile(name);
  }
}
