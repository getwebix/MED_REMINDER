import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../core/invites/family_invite.dart';
import '../../core/invites/member_access.dart';

/// A profile and the people (other than the owner) who have access to it.
class ProfileAccess {
  const ProfileAccess({
    required this.profileName,
    required this.isOwner,
    required this.members,
  });

  final String profileName;

  /// The signed-in user owns the profile (only an owner changes access).
  final bool isOwner;
  final List<MemberAccess> members;
}

/// Everything the Permissions screen reads and writes. A seam, so the screen
/// can be tested without Firebase. These changes need the server (the person
/// is affected at once), so they fail when there is no connection.
abstract class PermissionsSource {
  Future<ProfileAccess?> load(String profileId);

  /// Saves one member's role, permissions and health access.
  Future<void> save(String profileId, MemberAccess member);

  /// Takes a member off the profile completely.
  Future<void> remove(String profileId, String uid);
}

/// The real source: Firestore.
class FirebasePermissionsSource implements PermissionsSource {
  FirebasePermissionsSource(this._currentUid);

  final String? Function() _currentUid;

  static const Duration _timeout = Duration(seconds: 15);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _profile(String id) =>
      _db.collection('profiles').doc(id);

  @override
  Future<ProfileAccess?> load(String profileId) async {
    final snap = await _profile(profileId).get().timeout(_timeout);
    final data = snap.data();
    if (!snap.exists || data == null) return null;

    final ownerUid = data['ownerUid'] as String? ?? '';
    final roles = Map<String, dynamic>.from(data['roles'] as Map? ?? {});
    final permissions = Map<String, dynamic>.from(
      data['permissions'] as Map? ?? {},
    );
    final healthUids = List<String>.from(data['healthUids'] as List? ?? []);
    final memberUids = List<String>.from(data['memberUids'] as List? ?? [])
      ..removeWhere((u) => u == ownerUid);

    final members = <MemberAccess>[];
    for (final uid in memberUids) {
      var name = '';
      DateTime? joinedAt;
      try {
        final claim = await _profile(profileId)
            .collection('inviteClaims')
            .doc(uid)
            .get()
            .timeout(_timeout);
        final c = claim.data();
        if (c != null) {
          name = (c['displayName'] as String?)?.trim() ?? '';
          final at = c['createdAt'];
          if (at is Timestamp) joinedAt = at.toDate();
        }
      } catch (e) {
        // The name is only a label: the person is listed without it.
        debugPrint('Permissions: a member name was not read — $e');
      }
      members.add(
        MemberAccess.fromProfile(
          uid: uid,
          roles: roles,
          permissions: permissions,
          healthUids: healthUids,
          name: name,
          joinedAt: joinedAt,
        ),
      );
    }
    members.sort((a, b) {
      final x = a.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final y = b.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return x.compareTo(y);
    });

    return ProfileAccess(
      profileName: (data['name'] as String?)?.trim() ?? '',
      isOwner: ownerUid == _currentUid(),
      members: members,
    );
  }

  @override
  Future<void> save(String profileId, MemberAccess member) async {
    final m = member.normalized();
    final isCaregiver = m.role == InviteRole.caregiver;
    await _profile(profileId)
        .update({
          'roles.${m.uid}': m.role.name,
          'permissions.${m.uid}': {
            'editMedications': isCaregiver && m.editMedications,
            'logDoses': isCaregiver && m.logDoses,
          },
          'healthUids': m.health
              ? FieldValue.arrayUnion([m.uid])
              : FieldValue.arrayRemove([m.uid]),
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(_timeout);
  }

  @override
  Future<void> remove(String profileId, String uid) async {
    await _profile(profileId)
        .update({
          'memberUids': FieldValue.arrayRemove([uid]),
          'healthUids': FieldValue.arrayRemove([uid]),
          'roles.$uid': FieldValue.delete(),
          'permissions.$uid': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(_timeout);
    try {
      await _profile(profileId)
          .collection('inviteClaims')
          .doc(uid)
          .delete()
          .timeout(_timeout);
    } catch (e) {
      // The access is gone; only the join record stayed.
      debugPrint('Permissions: join record not removed (${e.runtimeType})');
    }
  }
}
