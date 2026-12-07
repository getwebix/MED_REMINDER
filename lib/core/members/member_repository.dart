/// A person whose medicines the app keeps.
class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.displayName,
    this.accountId,
    this.relationship,
    this.profileImagePath,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// The id of the profile document.
  final String id;

  final String? accountId;
  final String displayName;
  final String? relationship;

  /// A file on this phone, or an https address.
  final String? profileImagePath;

  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  MemberProfile copyWith({
    String? id,
    String? accountId,
    String? displayName,
    String? relationship,
    String? profileImagePath,
    bool removeProfileImage = false,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MemberProfile(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      displayName: displayName ?? this.displayName,
      relationship: relationship ?? this.relationship,
      profileImagePath: removeProfileImage
          ? null
          : profileImagePath ?? this.profileImagePath,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Where the family members come from.
abstract class MemberRepository {
  /// The active members, live.
  Stream<List<MemberProfile>> watchActiveMembers();

  /// The active members, once.
  Future<List<MemberProfile>> getActiveMembers();

  /// One member by id.
  Future<MemberProfile?> getMemberById(String memberId);

  /// Creates or updates a member.
  Future<void> saveMember(MemberProfile member);

  /// Changes whether a member is active.
  Future<void> setMemberActive({
    required String memberId,
    required bool isActive,
  });

  /// Creates first members where needed.
  Future<void> seedInitialMembersIfNeeded();
}
