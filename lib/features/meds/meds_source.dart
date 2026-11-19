import '../../models/medication.dart';
import '../../repositories/medication_repository.dart';

/// Where the Meds list gets the medications of a profile from. A seam so the
/// screen tests without Firebase.
abstract class MedsSource {
  /// The active medications of [profileId], live.
  Stream<List<Medication>> watchActive(String profileId);

  /// The archived (discontinued) medications of [profileId], live.
  Stream<List<Medication>> watchArchived(String profileId);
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
}
