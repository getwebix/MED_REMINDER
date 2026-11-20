import '../../core/vitals/symptom_entry.dart';
import '../../models/medication.dart';
import '../../repositories/firebase_symptom_repository.dart';
import '../../repositories/medication_repository.dart';

/// What the Add Symptom form needs from the backend. A seam, so the form can
/// be tested without Firebase.
abstract class AddSymptomSource {
  /// The active medicines of [profileId], to link a symptom to one.
  Future<List<Medication>> activeMedications(String profileId);

  /// Saves the symptom for [profileId].
  Future<void> add(String profileId, SymptomEntry entry);
}

/// The real source: Firestore.
class FirebaseAddSymptomSource implements AddSymptomSource {
  @override
  Future<List<Medication>> activeMedications(String profileId) {
    return MedicationRepository.instance
        .watchActiveMedications(profileId)
        .first;
  }

  @override
  Future<void> add(String profileId, SymptomEntry entry) {
    return FirebaseSymptomRepository.instance.add(profileId, entry);
  }
}
