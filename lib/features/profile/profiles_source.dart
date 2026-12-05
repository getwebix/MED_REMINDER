import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/profile.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/medication_repository.dart';
import 'profiles_data.dart';

/// Where the Profiles list gets its data from. A seam, so the screen can be
/// tested without Firebase.
abstract class ProfilesSource {
  /// The profiles the signed-in user belongs to, live.
  Stream<List<ManagedProfile>> watch();

  /// How many active medicines a profile has; null when it cannot be read
  /// (never a made-up 0).
  Future<int?> activeMedicationCount(String profileId);

  /// The signed-in user leaves a profile they do not own (their access only;
  /// what they recorded stays). Throws when it fails.
  Future<void> leave(String profileId);
}

/// The real source: Firestore.
class FirebaseProfilesSource implements ProfilesSource {
  @override
  Stream<List<ManagedProfile>> watch() {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null) return Stream.value(const []);

    return FirebaseFirestore.instance
        .collection('profiles')
        .where('memberUids', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map((doc) {
            final profile = Profile.fromFirestore(doc);
            return ManagedProfile(
              memberId: profile.id,
              displayName: profile.name,
              isSelf: profile.kind == ProfileKind.self,
              isOwner: profile.ownerUid == uid,
              relationship: profile.relationship,
              imagePath: profile.avatarPath,
            );
          }).toList();
          // The user's own profile first, then A to Z.
          list.sort((a, b) {
            if (a.isSelf != b.isSelf) return a.isSelf ? -1 : 1;
            return a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            );
          });
          return list;
        });
  }

  @override
  Future<int?> activeMedicationCount(String profileId) async {
    try {
      final meds = await MedicationRepository.instance
          .watchActiveMedications(profileId)
          .first;
      return meds.length;
    } catch (e) {
      debugPrint('Profiles: medicine count not read — $e');
      return null;
    }
  }

  @override
  Future<void> leave(String profileId) async {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null) throw StateError('Not signed in');
    await FirebaseFirestore.instance
        .collection('profiles')
        .doc(profileId)
        .update({
          'memberUids': FieldValue.arrayRemove([uid]),
          'healthUids': FieldValue.arrayRemove([uid]),
          'roles.$uid': FieldValue.delete(),
          'permissions.$uid': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(const Duration(seconds: 15));
  }
}
