import 'package:flutter/foundation.dart';

import 'local_profile_repository.dart';
import 'profile_repository.dart';

/// The profile the app is currently showing (the signed-in user's own or one
/// they look after): its id, name and picture. Screens and [AppAvatar] listen
/// to it.
///
/// The stable [memberId] is the identity; the display name can change. Until a
/// profile has been chosen or restored the name is empty (it is never a
/// made-up person).
class ProfileController extends ChangeNotifier {
  ProfileController._({ProfileRepository? repository})
    : _repository = repository ?? const LocalProfileRepository();

  static final ProfileController instance = ProfileController._();

  final ProfileRepository _repository;

  String? _memberId;
  String _displayName = '';
  String? _profileImagePath;

  bool _isInitialized = false;
  bool _isLoading = false;

  String? get memberId => _memberId;

  /// Empty until a profile is chosen or restored.
  String get displayName => _displayName;

  /// A local file path or an https picture address; null when there is none.
  String? get profileImagePath => _profileImagePath;

  /// The small picture copy stored in the selected profile
  /// (`data:image/jpeg;base64,...`), shown when this phone does not have the
  /// picture file (a profile someone else shared).
  String? _sharedThumb;
  String? get sharedThumb => _sharedThumb;

  void setSharedThumb(String? value) {
    if (value == _sharedThumb) return;
    _sharedThumb = value;
    notifyListeners();
  }

  bool get isInitialized => _isInitialized;

  bool get isLoading => _isLoading;

  /// Restores the last selected profile (id first, then name and picture when
  /// they belong to that same profile). A failure leaves the app usable with
  /// no profile selected.
  Future<void> initialize() async {
    if (_isInitialized || _isLoading) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final selectedMemberId = await _repository.loadSelectedMemberId();
      final storedProfile = await _repository.loadSelectedProfile();

      final cleanSelectedMemberId = selectedMemberId?.trim();

      if (cleanSelectedMemberId != null && cleanSelectedMemberId.isNotEmpty) {
        _memberId = cleanSelectedMemberId;
      }

      if (storedProfile != null) {
        // The stored profile is the fallback when no id was saved on its own.
        _memberId ??= storedProfile.memberId;

        // Name and picture are only applied when they belong to the restored
        // profile.
        if (_memberId == storedProfile.memberId) {
          _displayName = storedProfile.displayName;
          _profileImagePath = storedProfile.profileImagePath;
        }
      }
    } catch (error, stackTrace) {
      debugPrint('Profile initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      _isInitialized = true;

      notifyListeners();
    }
  }

  /// No profile is selected any more (the account left this phone).
  void clear() {
    _memberId = null;
    _displayName = '';
    _profileImagePath = null;
    notifyListeners();
  }

  /// Switches the app to another profile.
  Future<void> selectProfile({
    String? memberId,
    required String displayName,
    String? profileImagePath,
  }) async {
    final cleanName = displayName.trim();

    if (cleanName.isEmpty) {
      return;
    }

    final resolvedMemberId = _resolveMemberId(
      suppliedMemberId: memberId,
      displayName: cleanName,
    );

    final normalizedImagePath = _normalizePath(profileImagePath);

    final changed =
        _memberId != resolvedMemberId ||
        _displayName != cleanName ||
        _profileImagePath != normalizedImagePath;

    if (!changed) {
      // Nothing changed, but the saved selection is written again so an older
      // or damaged saved state heals itself.
      await _repository.saveSelectedMemberId(resolvedMemberId);
      return;
    }

    _memberId = resolvedMemberId;
    _displayName = cleanName;
    _profileImagePath = normalizedImagePath;

    notifyListeners();

    await _persistCurrentProfile();
  }

  /// Stores a new picture for the selected profile.
  Future<void> saveProfileImage(String sourcePath) async {
    final currentMemberId = _memberId;

    if (currentMemberId == null || currentMemberId.isEmpty) {
      throw StateError(
        'Profile image cannot be saved before a member is selected.',
      );
    }

    final storedPath = await _repository.saveProfileImage(
      memberId: currentMemberId,
      sourcePath: sourcePath,
    );

    _profileImagePath = storedPath;

    notifyListeners();

    await _persistCurrentProfile();
  }

  /// Sets the picture value of the selected profile (null removes it from the
  /// state; the file itself is not touched).
  Future<void> updateProfileImage(String? imagePath) async {
    final normalizedPath = _normalizePath(imagePath);

    if (_profileImagePath == normalizedPath) {
      return;
    }

    _profileImagePath = normalizedPath;

    notifyListeners();

    await _persistCurrentProfile();
  }

  Future<void> updateDisplayName(String name) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty || cleanName == _displayName) {
      return;
    }

    _displayName = cleanName;

    notifyListeners();

    await _persistCurrentProfile();
  }

  /// Removes the picture of the selected profile (file and state).
  Future<void> removeProfileImage() async {
    final currentMemberId = _memberId;

    if (currentMemberId == null || currentMemberId.isEmpty) {
      return;
    }

    final oldImagePath = _profileImagePath;

    if (oldImagePath == null) {
      return;
    }

    await _repository.removeProfileImage(
      memberId: currentMemberId,
      currentImagePath: oldImagePath,
    );

    _profileImagePath = null;

    notifyListeners();

    await _persistCurrentProfile();
  }

  /// Takes the profile the server says is current (id, name, picture).
  Future<void> syncFromBackend({
    required String memberId,
    required String displayName,
    String? profileImageUrl,
  }) async {
    _memberId = memberId;
    _displayName = displayName.trim();
    _profileImagePath = _normalizePath(profileImageUrl);

    notifyListeners();

    await _persistCurrentProfile();
  }

  Future<void> _persistCurrentProfile() async {
    final currentMemberId = _memberId;

    if (currentMemberId == null || currentMemberId.isEmpty) {
      return;
    }

    final profile = StoredProfile(
      memberId: currentMemberId,
      displayName: _displayName,
      profileImagePath: _profileImagePath,
    );

    await _repository.saveSelectedProfile(profile);
    await _repository.saveSelectedMemberId(currentMemberId);
  }

  /// A profile without an id (older local data) gets one made from its name.
  String _resolveMemberId({
    required String? suppliedMemberId,
    required String displayName,
  }) {
    final cleanId = suppliedMemberId?.trim();

    if (cleanId != null && cleanId.isNotEmpty) {
      return cleanId;
    }

    final normalizedName = displayName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    return 'local_$normalizedName';
  }

  String? _normalizePath(String? path) {
    final cleanPath = path?.trim();

    if (cleanPath == null || cleanPath.isEmpty) {
      return null;
    }

    return cleanPath;
  }
}
