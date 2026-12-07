/// What the app keeps on the phone about the selected profile. The only
/// implementation is `LocalProfileRepository`.
library;

class StoredProfile {
  const StoredProfile({
    required this.memberId,
    required this.displayName,
    this.profileImagePath,
  });

  /// The id of the profile document.
  final String memberId;

  final String displayName;

  /// A file on this phone, or an https address.
  final String? profileImagePath;

  StoredProfile copyWith({
    String? memberId,
    String? displayName,
    String? profileImagePath,
    bool removeProfileImage = false,
  }) {
    return StoredProfile(
      memberId: memberId ?? this.memberId,
      displayName: displayName ?? this.displayName,
      profileImagePath: removeProfileImage
          ? null
          : profileImagePath ?? this.profileImagePath,
    );
  }
}

abstract class ProfileRepository {
  /// The profile selected last time.
  Future<StoredProfile?> loadSelectedProfile();

  Future<void> saveSelectedProfile(StoredProfile profile);

  /// Copies a picked picture into the app's own storage; returns its path.
  Future<String> saveProfileImage({
    required String memberId,
    required String sourcePath,
  });

  /// Deletes the profile's picture.
  Future<void> removeProfileImage({
    required String memberId,
    String? currentImagePath,
  });

  Future<void> saveSelectedMemberId(String memberId);

  Future<String?> loadSelectedMemberId();
}
