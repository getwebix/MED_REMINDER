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
}
