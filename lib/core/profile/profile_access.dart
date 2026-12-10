import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

import 'profile_controller.dart';
import '../../repositories/auth_repository.dart';

/// What the signed-in person may do on one profile. The same checks as the
/// server rules (firestore.rules: canEditMedications, canLogDoses, canWrite,
/// canViewHealth, canWriteHealth), so the app never offers a change the
/// server would refuse.
@immutable
class ProfileAccess {
  const ProfileAccess({
    required this.isOwner,
    required this.isCaregiver,
    required this.editMedications,
    required this.logDoses,
    required this.health,
  });

  /// Everything allowed (the person's own profiles).
  static const ProfileAccess full = ProfileAccess(
    isOwner: true,
    isCaregiver: false,
    editMedications: true,
    logDoses: true,
    health: true,
  );

  /// Nothing allowed (a viewer, or not known yet).
  static const ProfileAccess readOnly = ProfileAccess(
    isOwner: false,
    isCaregiver: false,
    editMedications: false,
    logDoses: false,
    health: false,
  );

  final bool isOwner;
  final bool isCaregiver;
  final bool editMedications;
  final bool logDoses;

  /// The profile shares its health data with this person.
  final bool health;

  /// A viewer: may look, may change nothing.
  bool get isViewer => !isOwner && !isCaregiver;

  bool get canEditMedications => isOwner || (isCaregiver && editMedications);
  bool get canLogDoses => isOwner || (isCaregiver && logDoses);

  /// Allergies and other general records.
  bool get canWrite => isOwner || isCaregiver;
  bool get canViewHealth => isOwner || health;

  /// Vitals, symptoms, doctors, appointments, notes.
  bool get canWriteHealth => canViewHealth && (isOwner || isCaregiver);

  /// Reads the access of [uid] out of a profile document.
  factory ProfileAccess.fromProfile(String uid, Map<String, dynamic> data) {
    if (data['ownerUid'] == uid) return full;
    final roles = data['roles'];
    final role = roles is Map ? roles[uid] : null;
    final perms = data['permissions'];
    final mine = perms is Map ? perms[uid] : null;
    final map = mine is Map ? mine : const {};
    final health = data['healthUids'];
    final isCaregiver = role == 'caregiver';
    return ProfileAccess(
      isOwner: false,
      isCaregiver: isCaregiver,
      editMedications: isCaregiver && map['editMedications'] == true,
      logDoses: isCaregiver && map['logDoses'] == true,
      health: health is List && health.contains(uid),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProfileAccess &&
      other.isOwner == isOwner &&
      other.isCaregiver == isCaregiver &&
      other.editMedications == editMedications &&
      other.logDoses == logDoses &&
      other.health == health;

  @override
  int get hashCode =>
      Object.hash(isOwner, isCaregiver, editMedications, logDoses, health);
}

/// The access on the profile now shown ([ProfileController]); screens listen
/// to it to hide what the person may not change.
///
/// Until [start] (tests, previews) it says [ProfileAccess.full]: the server
/// rules still decide. Once started, a profile that is not read yet counts as
/// [ProfileAccess.readOnly].
class ProfileAccessController extends ValueNotifier<ProfileAccess> {
  ProfileAccessController._() : super(ProfileAccess.full);

  static final ProfileAccessController instance = ProfileAccessController._();

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  StreamSubscription<User?>? _auth;
  String? _watching;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    ProfileController.instance.addListener(_follow);
    _auth = FirebaseAuth.instance.authStateChanges().listen((_) => _follow());
    _follow();
  }

  void _follow() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final profileId = ProfileController.instance.memberId;
    final key = uid == null || profileId == null ? null : '$uid/$profileId';
    if (key == _watching) return;
    _watching = key;
    _sub?.cancel();
    _sub = null;
    if (key == null) {
      value = ProfileAccess.readOnly;
      return;
    }
    value = ProfileAccess.readOnly;
    _sub = FirebaseFirestore.instance
        .collection('profiles')
        .doc(profileId)
        .snapshots()
        .listen(
          (snap) {
            final data = snap.data();
            // The small picture copy, for phones without the owner's file.
            ProfileController.instance.setSharedThumb(
              data?['avatarThumb'] as String?,
            );
            value = data == null
                ? ProfileAccess.readOnly
                : ProfileAccess.fromProfile(uid!, data);
          },
          onError: (Object e) {
            debugPrint('ProfileAccess: not readable (${e.runtimeType})');
            value = ProfileAccess.readOnly;
          },
        );
  }

  @visibleForTesting
  void debugSet(ProfileAccess access) => value = access;

  @override
  void dispose() {
    _sub?.cancel();
    _auth?.cancel();
    super.dispose();
  }
}

/// Shows [child] only when the access on the profile shown allows it, and
/// follows changes (an owner who takes the right away hides it at once).
class AccessGate extends StatelessWidget {
  const AccessGate({
    super.key,
    required this.allow,
    required this.child,
    this.otherwise = const SizedBox.shrink(),
  });

  final bool Function(ProfileAccess access) allow;
  final Widget child;
  final Widget otherwise;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProfileAccess>(
      valueListenable: ProfileAccessController.instance,
      builder: (context, access, _) => allow(access) ? child : otherwise,
    );
  }
}

/// The name to greet and show for the signed-in person. On a profile they
/// own it is that profile's name (they may have changed it in Account); on
/// someone else's shared profile it is their own account name, not the
/// owner's.
String accountNameFor(String profileName) {
  if (ProfileAccessController.instance.value.isOwner) return profileName;
  String? own;
  try {
    own = AuthRepository.instance.currentDisplayName?.trim();
  } catch (_) {
    // No Firebase (tests).
  }
  return own == null || own.isEmpty ? profileName : own;
}

/// For an action that changes the profile shown: true when allowed. When not,
/// it says so (the person can view the profile, not change it) and returns
/// false, so nothing is written and nothing looks saved for a moment.
bool accessAllows(
  BuildContext context,
  bool Function(ProfileAccess access) allow,
) {
  if (allow(ProfileAccessController.instance.value)) return true;
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).accessReadOnly)),
  );
  return false;
}
