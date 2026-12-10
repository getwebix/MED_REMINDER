import '../../l10n/app_localizations.dart';
import '../../models/profile.dart';
import '../../core/members/profile_photo_sync.dart';

/// One profile in the Profiles list: a real profile the signed-in user can
/// switch to.
class ManagedProfile {
  const ManagedProfile({
    required this.memberId,
    required this.displayName,
    required this.isSelf,
    required this.isOwner,
    this.relationship,
    this.imagePath,
    this.sharedWith = 0,
  });

  /// How many people besides the owner can see this profile (owner only).
  final int sharedWith;

  /// The profile id (the same id the rest of the app uses).
  final String memberId;

  final String displayName;

  /// The signed-in user's own profile.
  final bool isSelf;

  /// The signed-in user owns this profile (only an owner sets permissions).
  final bool isOwner;

  /// How this person is related to the owner, as stored ("Mother", "Son"...);
  /// null when none was given.
  final String? relationship;

  final String? imagePath;

  /// How a stored profile looks to the signed-in user [uid].
  ///
  /// "Own" is the profile the user owns AND that is of kind self: someone
  /// else's own ("self") profile that was shared with the user is NOT the
  /// user's own, and is shown (and left) like any shared profile.
  static ManagedProfile fromProfile(Profile profile, String uid) {
    final owned = profile.ownerUid == uid;
    return ManagedProfile(
      memberId: profile.id,
      displayName: profile.name,
      isSelf: owned && profile.kind == ProfileKind.self,
      isOwner: owned,
      // Someone else's relationship words describe THEM, not the profile.
      relationship: owned ? profile.relationship : null,
      imagePath: ProfilePhotoSync.pick(profile.avatarPath, profile.avatarThumb),
      sharedWith: owned
          ? profile.memberUids.where((m) => m != profile.ownerUid).length
          : 0,
    );
  }
}

/// Words for the relationship a profile stores.
class RelationshipTexts {
  RelationshipTexts._();

  /// The stored relationship in the app language. A relationship the app
  /// does not know (typed by hand elsewhere) is shown as stored; none at all
  /// shows "Self" for the user's own profile and "Family member" otherwise.
  static String of(
    AppLocalizations l10n, {
    required String? stored,
    required bool isSelf,
  }) {
    final value = stored?.trim() ?? '';
    if (value.isEmpty) return isSelf ? l10n.relSelf : l10n.relMember;
    return switch (value.toLowerCase()) {
      'self' => l10n.relSelf,
      'mother' => l10n.relMother,
      'father' => l10n.relFather,
      'son' => l10n.relSon,
      'daughter' => l10n.relDaughter,
      'other' => l10n.relOther,
      _ => value,
    };
  }
}
