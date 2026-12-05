import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/invites/family_invite.dart';
import '../../repositories/auth_repository.dart';

/// Everything the "Join with a code" screen reads and writes. A seam, so the
/// screen can be tested without Firebase.
abstract class JoinSource {
  /// The signed-in user (null when nobody is).
  String? get currentUid;

  /// The invite for [code] (already a valid, normalised code), or null when
  /// there is none. Throws when it cannot be read.
  Future<FamilyInvite?> lookup(String code);

  /// True when the user can already read the profile (so is already on it).
  Future<bool> alreadyHasAccess(String profileId);

  /// Accepts the invite: puts the user on the profile with exactly what the
  /// invite offers. Throws when the server refuses (the invite was just used,
  /// revoked or expired, or the profile is full).
  Future<void> accept(FamilyInvite invite);
}

/// The real source: Firestore.
class FirebaseJoinSource implements JoinSource {
  static const Duration _timeout = Duration(seconds: 15);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  String? get currentUid => AuthRepository.instance.currentUid;

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);

  @override
  Future<FamilyInvite?> lookup(String code) async {
    final snap = await _db
        .collection('invites')
        .doc(code)
        .get()
        .timeout(_timeout);
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return FamilyInvite.fromMap(snap.id, data, toDate: _date);
  }

  @override
  Future<bool> alreadyHasAccess(String profileId) async {
    try {
      await _db
          .collection('profiles')
          .doc(profileId)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      return true;
    } catch (e) {
      // Not a member: the server refuses the read. (Also covers no network;
      // the accept that follows then reports its own failure.)
      debugPrint('Join: the profile is not readable yet — $e');
      return false;
    }
  }

  @override
  Future<void> accept(FamilyInvite invite) async {
    final uid = currentUid;
    if (uid == null) throw StateError('Not signed in');

    // The three writes the server rules expect together (see
    // firestore.rules, "FAMILY INVITES"): each checks the other two.
    var name = FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
    if (name.length > 100) name = name.substring(0, 100);
    final batch = _db.batch();
    batch.update(_db.collection('invites').doc(invite.code), {
      'status': 'accepted',
      'acceptedBy': uid,
      'acceptedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db
          .collection('profiles')
          .doc(invite.profileId)
          .collection('inviteClaims')
          .doc(uid),
      {
        'code': invite.code,
        'createdAt': FieldValue.serverTimestamp(),
        // So the owner can see WHO joined (names are not readable otherwise).
        if (name.isNotEmpty) 'displayName': name,
      },
    );
    final isCaregiver = invite.role == InviteRole.caregiver;
    batch.update(_db.collection('profiles').doc(invite.profileId), {
      'memberUids': FieldValue.arrayUnion([uid]),
      'roles.$uid': invite.role.name,
      'permissions.$uid': {
        'editMedications': isCaregiver && invite.editMedications,
        'logDoses': isCaregiver && invite.logDoses,
      },
      if (invite.health) 'healthUids': FieldValue.arrayUnion([uid]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit().timeout(_timeout);
  }
}
