import '../../core/doctors/prescriber_models.dart';
import '../../core/queued_write.dart';
import '../../core/services/pro_access.dart';
import '../../models/medication.dart';
import '../../repositories/firebase_prescriber_repository.dart';
import '../../repositories/medication_repository.dart';

/// Everything the Add / Edit Doctor form reads and writes. A seam, so the
/// form can be tested without Firebase.
abstract class DoctorFormSource {
  /// Whether this profile's plan allows saving. Throws when it is unknown.
  Future<bool> canWrite(String profileId);

  /// The profile's active medicines (for the link switches). Throws when they
  /// cannot be read.
  Future<List<Medication>> activeMedications(String profileId);

  /// Saves a new doctor and returns its id.
  Future<({String id, SaveOutcome outcome})> add(
    String profileId,
    Prescriber doctor,
  );

  Future<SaveOutcome> update(String profileId, Prescriber doctor);

  Future<SaveOutcome> delete(String profileId, String doctorId);

  Future<SaveOutcome> setLinks(
    String profileId,
    String doctorId, {
    required Iterable<String> toLink,
    required Iterable<String> toUnlink,
  });
}

/// The real source: Firestore.
class FirebaseDoctorFormSource implements DoctorFormSource {
  FirebasePrescriberRepository get _repo =>
      FirebasePrescriberRepository.instance;

  @override
  Future<bool> canWrite(String profileId) => ProAccess.gate.canWrite(profileId);

  @override
  Future<List<Medication>> activeMedications(String profileId) =>
      MedicationRepository.instance.watchActiveMedications(profileId).first;

  @override
  Future<({String id, SaveOutcome outcome})> add(
    String profileId,
    Prescriber doctor,
  ) async {
    final id = _repo.newId(profileId);
    final outcome = await queuedWrite(
      () => _repo.add(profileId, doctor, id: id),
    );
    return (id: id, outcome: outcome);
  }

  @override
  Future<SaveOutcome> update(String profileId, Prescriber doctor) =>
      queuedWrite(() => _repo.update(profileId, doctor));

  @override
  Future<SaveOutcome> delete(String profileId, String doctorId) =>
      queuedWrite(() => _repo.delete(profileId, doctorId));

  @override
  Future<SaveOutcome> setLinks(
    String profileId,
    String doctorId, {
    required Iterable<String> toLink,
    required Iterable<String> toUnlink,
  }) => queuedWrite(
    () => _repo.setMedicationLinks(
      profileId,
      doctorId,
      toLink: toLink,
      toUnlink: toUnlink,
    ),
  );
}
