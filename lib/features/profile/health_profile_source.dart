import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/queued_write.dart';
import '../../models/profile.dart';
import '../../repositories/auth_repository.dart';
import '../meds/allergies_data.dart';
import '../meds/allergies_source.dart';

/// What the Health Profile setup screen starts from: the conditions on the
/// user's own profile and the allergies already on file.
class HealthProfileData {
  const HealthProfileData({
    required this.profileId,
    required this.conditions,
    required this.allergies,
  });

  final String profileId;
  final List<String> conditions;
  final List<AllergyRecord> allergies;
}

/// Everything the Health Profile setup screen reads and writes. A seam, so
/// the screen can be tested without Firebase.
abstract class HealthProfileSource {
  /// The user's OWN profile with its conditions and allergies. Null when the
  /// user has no profile yet. Throws when it cannot be read.
  Future<HealthProfileData?> load();

  /// Replaces the profile's conditions, adds the allergies in [addAllergies]
  /// and deletes the ones in [removeAllergyIds].
  Future<SaveOutcome> save({
    required String profileId,
    required List<String> conditions,
    required List<String> addAllergies,
    required List<String> removeAllergyIds,
  });
}

/// The real source: Firestore.
class FirebaseHealthProfileSource implements HealthProfileSource {
  FirebaseHealthProfileSource({AllergiesSource? allergies})
    : _allergies = allergies ?? FirebaseAllergiesSource();

  final AllergiesSource _allergies;

  @override
  Future<HealthProfileData?> load() async {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null) return null;

    final snapshot = await FirebaseFirestore.instance
        .collection('profiles')
        .where('memberUids', arrayContains: uid)
        .get();
    if (snapshot.docs.isEmpty) return null;

    // The user's own profile: the one of kind "self" they own; otherwise the
    // first one they own. Never a profile only shared with them.
    final profiles = snapshot.docs.map(Profile.fromFirestore).toList();
    Profile? mine;
    for (final p in profiles) {
      if (p.ownerUid == uid && p.kind == ProfileKind.self) mine = p;
    }
    mine ??= profiles.where((p) => p.ownerUid == uid).firstOrNull;
    if (mine == null) return null;

    final allergies = await _allergies.watch(mine.id).first;
    return HealthProfileData(
      profileId: mine.id,
      conditions: List<String>.from(mine.conditions),
      allergies: allergies,
    );
  }

  @override
  Future<SaveOutcome> save({
    required String profileId,
    required List<String> conditions,
    required List<String> addAllergies,
    required List<String> removeAllergyIds,
  }) {
    return queuedWrite(() async {
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(profileId)
          .set({
            'conditions': conditions,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      for (final name in addAllergies) {
        // Details (kind, severity, reaction) are set later on the Allergies
        // screen; until then the careful values are used.
        await _allergies.save(
          profileId: profileId,
          name: name,
          category: AllergyCategory.other,
          severity: AllergySeverity.high,
          symptoms: '',
        );
      }
      for (final id in removeAllergyIds) {
        await _allergies.remove(profileId: profileId, id: id);
      }
    });
  }
}
