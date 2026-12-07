import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/dose_zone.dart';
import '../../core/invites/family_invite.dart';
import '../../repositories/auth_repository.dart';

/// What the Invite screen needs to know about the profile being shared.
class InviteProfileInfo {
  const InviteProfileInfo({required this.name, required this.isOwner});

  final String name;

  /// The signed-in user owns the profile (only the owner may invite).
  final bool isOwner;
}

/// Everything the Invite screen reads and writes. A seam, so the screen can be
/// tested without Firebase.
///
/// Invites and new profiles need the server (the code must exist before
/// anyone can use it), so these calls are not "saved on this phone"
/// offline writes: they fail when there is no connection.
abstract class InviteSource {
  /// Null when the profile does not exist or cannot be read.
  Future<InviteProfileInfo?> profileInfo(String profileId);

  /// Creates an invite for [profileId] and returns it (with its code).
  Future<FamilyInvite> createInvite({
    required String profileId,
    required String profileName,
    required InviteOffer offer,
    String? relationship,
  });

  /// The invites of [profileId] that can still be accepted, newest first.
  Future<List<FamilyInvite>> openInvites(String profileId);

  Future<void> revoke(String code);

  /// Creates a dependent profile owned by the user; returns its id.
  Future<String> createDependent({required String name, String? relationship});
}

/// The real source: Firestore.
class FirebaseInviteSource implements InviteSource {
  /// How long an invite can be used.
  static const Duration validFor = Duration(days: 7);

  static const Duration _timeout = Duration(seconds: 15);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String _uid() {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null) throw StateError('Not signed in');
    return uid;
  }

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : (value is DateTime ? value : null);

  @override
  Future<InviteProfileInfo?> profileInfo(String profileId) async {
    final uid = _uid();
    final snap = await _db
        .collection('profiles')
        .doc(profileId)
        .get()
        .timeout(_timeout);
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return InviteProfileInfo(
      name: (data['name'] as String?)?.trim() ?? '',
      isOwner: data['ownerUid'] == uid,
    );
  }

  @override
  Future<FamilyInvite> createInvite({
    required String profileId,
    required String profileName,
    required InviteOffer offer,
    String? relationship,
  }) async {
    final uid = _uid();
    final o = offer.normalized();
    final inviterName =
        FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';

    Object? lastError;
    // A clash of two random codes is practically impossible; one retry covers
    // it anyway.
    for (var attempt = 0; attempt < 2; attempt++) {
      final code = InviteCode.generate();
      final expiresAt = DateTime.now().add(validFor);
      try {
        await _db
            .collection('invites')
            .doc(code)
            .set({
              'profileId': profileId,
              'inviterUid': uid,
              'inviterName': inviterName.length > 100
                  ? inviterName.substring(0, 100)
                  : inviterName,
              'profileName': profileName,
              'role': o.role.name,
              'editMedications': o.editMedications,
              'logDoses': o.logDoses,
              'health': o.health,
              if (relationship != null && relationship.trim().isNotEmpty)
                'relationship': relationship.trim(),
              'status': 'pending',
              'acceptedBy': null,
              'createdAt': FieldValue.serverTimestamp(),
              'expiresAt': Timestamp.fromDate(expiresAt),
            })
            .timeout(_timeout);
        return FamilyInvite(
          code: code,
          profileId: profileId,
          profileName: profileName,
          inviterName: inviterName,
          role: o.role,
          editMedications: o.editMedications,
          logDoses: o.logDoses,
          health: o.health,
          status: InviteStatus.pending,
          createdAt: DateTime.now(),
          expiresAt: expiresAt,
          relationship: relationship,
          inviterUid: uid,
        );
      } on TimeoutException {
        // The write may still arrive; a second code would make two invites.
        rethrow;
      } catch (e) {
        lastError = e;
        debugPrint('Invite: create attempt $attempt failed (${e.runtimeType})');
      }
    }
    throw lastError ?? StateError('Invite could not be created');
  }

  @override
  Future<List<FamilyInvite>> openInvites(String profileId) async {
    final uid = _uid();
    final snap = await _db
        .collection('invites')
        .where('inviterUid', isEqualTo: uid)
        .get()
        .timeout(_timeout);
    final now = DateTime.now();
    final list =
        [
            for (final d in snap.docs)
              FamilyInvite.fromMap(d.id, d.data(), toDate: _date),
          ].where((i) => i.profileId == profileId && i.isOpen(now)).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> revoke(String code) async {
    await _db
        .collection('invites')
        .doc(code)
        .update({'status': 'revoked'})
        .timeout(_timeout);
  }

  @override
  Future<String> createDependent({
    required String name,
    String? relationship,
  }) async {
    final uid = _uid();
    final timezone = await DoseZone.phoneZoneNameOrUtc();
    final ref = _db.collection('profiles').doc();
    final now = FieldValue.serverTimestamp();
    await ref
        .set({
          'ownerUid': uid,
          'kind': 'dependent',
          'name': name,
          'timezone': timezone,
          'roles': {uid: 'owner'},
          'memberUids': [uid],
          'healthUids': [uid],
          'permissions': {},
          'dob': null,
          'relationship': relationship,
          'color': '#4F46E5',
          'missedAfterMin': 30,
          'conditions': <String>[],
          'archivedAt': null,
          'createdAt': now,
          'updatedAt': now,
        })
        .timeout(_timeout);
    return ref.id;
  }
}
