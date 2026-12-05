import 'family_invite.dart';

/// What one person (not the owner) may do on a profile.
class MemberAccess {
  const MemberAccess({
    required this.uid,
    required this.name,
    required this.role,
    required this.editMedications,
    required this.logDoses,
    required this.health,
    this.joinedAt,
  });

  final String uid;

  /// The name the person gave when they joined; empty when unknown.
  final String name;
  final InviteRole role;
  final bool editMedications;
  final bool logDoses;

  /// May see health data (the profile's health list).
  final bool health;
  final DateTime? joinedAt;

  /// A viewer is read-only, whatever the flags say.
  MemberAccess normalized() => role == InviteRole.viewer
      ? copyWith(editMedications: false, logDoses: false)
      : this;

  MemberAccess copyWith({
    InviteRole? role,
    bool? editMedications,
    bool? logDoses,
    bool? health,
  }) => MemberAccess(
    uid: uid,
    name: name,
    role: role ?? this.role,
    editMedications: editMedications ?? this.editMedications,
    logDoses: logDoses ?? this.logDoses,
    health: health ?? this.health,
    joinedAt: joinedAt,
  );

  bool sameAccessAs(MemberAccess other) {
    final a = normalized();
    final b = other.normalized();
    return a.role == b.role &&
        a.editMedications == b.editMedications &&
        a.logDoses == b.logDoses &&
        a.health == b.health;
  }

  /// Reads one member out of a profile document's maps.
  static MemberAccess fromProfile({
    required String uid,
    required Map<String, dynamic> roles,
    required Map<String, dynamic> permissions,
    required List<String> healthUids,
    String name = '',
    DateTime? joinedAt,
  }) {
    final perm = permissions[uid];
    final map = perm is Map ? perm : const {};
    return MemberAccess(
      uid: uid,
      name: name,
      role: InviteRole.fromName(roles[uid] as String?),
      editMedications: map['editMedications'] == true,
      logDoses: map['logDoses'] == true,
      health: healthUids.contains(uid),
      joinedAt: joinedAt,
    ).normalized();
  }
}
