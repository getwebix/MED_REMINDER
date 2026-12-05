import 'dart:math';

/// What someone invited to a profile may do.
enum InviteRole {
  /// Sees the profile, changes nothing.
  viewer,

  /// Helps look after the profile: what exactly is set by the permissions.
  caregiver;

  static InviteRole fromName(String? value) =>
      value == 'caregiver' ? InviteRole.caregiver : InviteRole.viewer;
}

/// Where an invite stands.
enum InviteStatus {
  pending,
  accepted,
  revoked;

  static InviteStatus fromName(String? value) => switch (value) {
    'accepted' => InviteStatus.accepted,
    'revoked' => InviteStatus.revoked,
    _ => InviteStatus.pending,
  };
}

/// What an invite offers, as the owner chose it.
class InviteOffer {
  const InviteOffer({
    required this.role,
    this.editMedications = false,
    this.logDoses = false,
    this.health = false,
  });

  final InviteRole role;

  /// May add and change the profile's medicines (caregivers only).
  final bool editMedications;

  /// May record doses taken / skipped (caregivers only).
  final bool logDoses;

  /// May see health data (vitals, symptoms, doctors, ...).
  final bool health;

  /// A viewer is read-only, whatever the flags say.
  InviteOffer normalized() => role == InviteRole.viewer
      ? InviteOffer(role: role, health: health)
      : this;
}

/// One invite as stored in `invites/{code}`.
class FamilyInvite {
  const FamilyInvite({
    required this.code,
    required this.profileId,
    required this.profileName,
    required this.inviterName,
    required this.role,
    required this.editMedications,
    required this.logDoses,
    required this.health,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.relationship,
    this.acceptedBy,
    this.inviterUid,
  });

  final String code;
  final String profileId;
  final String profileName;
  final String inviterName;
  final InviteRole role;
  final bool editMedications;
  final bool logDoses;
  final bool health;
  final InviteStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? relationship;
  final String? acceptedBy;

  /// The user who created the invite (the profile's owner).
  final String? inviterUid;

  bool inviterUidIs(String? uid) => uid != null && inviterUid == uid;

  bool isExpired(DateTime now) => !expiresAt.isAfter(now);

  /// Can still be accepted.
  bool isOpen(DateTime now) =>
      status == InviteStatus.pending && !isExpired(now);

  /// Reads a stored invite. [toDate] turns a stored time (a Firestore
  /// Timestamp, a DateTime or null) into a DateTime.
  static FamilyInvite fromMap(
    String code,
    Map<String, dynamic> data, {
    required DateTime? Function(Object? value) toDate,
  }) {
    String text(String key) => (data[key] as String?)?.trim() ?? '';
    return FamilyInvite(
      code: code,
      profileId: text('profileId'),
      profileName: text('profileName'),
      inviterName: text('inviterName'),
      role: InviteRole.fromName(data['role'] as String?),
      editMedications: data['editMedications'] == true,
      logDoses: data['logDoses'] == true,
      health: data['health'] == true,
      status: InviteStatus.fromName(data['status'] as String?),
      createdAt:
          toDate(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      expiresAt:
          toDate(data['expiresAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      relationship: (data['relationship'] as String?)?.trim(),
      acceptedBy: data['acceptedBy'] as String?,
      inviterUid: data['inviterUid'] as String?,
    );
  }
}

/// The secret code of an invite: 12 characters that are easy to read out and
/// to type (no 0, 1, I, O). The same alphabet is checked by the server rules.
class InviteCode {
  InviteCode._();

  static const String alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const int length = 12;

  /// A new random code.
  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return String.fromCharCodes(
      List.generate(
        length,
        (_) => alphabet.codeUnitAt(r.nextInt(alphabet.length)),
      ),
    );
  }

  /// "ABCD-EFGH-JKMN" for showing.
  static String format(String code) {
    final parts = <String>[];
    for (var i = 0; i < code.length; i += 4) {
      parts.add(code.substring(i, min(i + 4, code.length)));
    }
    return parts.join('-');
  }

  /// What was typed or pasted as a code: capitals, spaces and dashes ignored.
  /// Null when it is not a valid code.
  static String? parse(String? input) {
    final cleaned = (input ?? '').toUpperCase().replaceAll(
      RegExp(r'[\s\-_.]'),
      '',
    );
    if (cleaned.length != length) return null;
    for (final unit in cleaned.codeUnits) {
      if (!alphabet.codeUnits.contains(unit)) return null;
    }
    return cleaned;
  }
}
