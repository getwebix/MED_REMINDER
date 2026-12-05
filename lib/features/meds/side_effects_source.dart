import 'package:flutter/foundation.dart';

import '../../repositories/firebase_symptom_repository.dart';
import '../../repositories/medication_repository.dart';
import 'side_effects_data.dart';

/// Where the Side Effects screen gets its entries from. A seam, so the screen
/// can be tested without Firebase.
abstract class SideEffectsSource {
  /// The side effects of [profileId], newest first, with the name of the
  /// medicine each one is linked to.
  ///
  /// Throws when the symptoms themselves cannot be read. The medicine names
  /// are only labels: if they cannot be read the entries still come back,
  /// just without the medicine line.
  Future<List<SideEffectEntry>> load(String profileId);

  /// Removes one entry (only its creator or the profile owner may).
  Future<void> delete(String profileId, String id);

  /// Changes the note of one entry (null or empty removes it). Only the note
  /// of a saved entry can change.
  Future<void> updateNote(String profileId, String id, String? note);
}

/// The real source: `profiles/{profileId}/symptoms` and the medications.
class FirebaseSideEffectsSource implements SideEffectsSource {
  @override
  Future<List<SideEffectEntry>> load(String profileId) async {
    final symptoms = await FirebaseSymptomRepository.instance.list(profileId);

    final labels = <String, MedicationLabel>{};
    try {
      // Active and archived: a symptom may point at a discontinued medicine.
      final meds = await MedicationRepository.instance
          .watchAllMedications(profileId)
          .first;
      for (final m in meds) {
        labels[m.id] = (name: m.name, strength: m.strength ?? '');
      }
    } catch (e) {
      debugPrint('Side effects: medicine names not loaded: $e');
    }

    return SideEffectsData.fromSymptoms(symptoms, labels);
  }

  @override
  Future<void> delete(String profileId, String id) {
    return FirebaseSymptomRepository.instance.delete(profileId, id);
  }

  @override
  Future<void> updateNote(String profileId, String id, String? note) {
    return FirebaseSymptomRepository.instance.updateNotes(profileId, id, note);
  }
}
