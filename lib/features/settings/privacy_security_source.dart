import '../../core/services/ai_consent_service.dart';
import '../../core/services/app_lock_service.dart';

/// What the Privacy & Security screen reads and changes outside itself: the
/// app lock (this phone only) and the permission to use the AI assistant. The
/// real one uses the services; tests use a fake.
abstract class PrivacySource {
  /// Whether the app asks for the phone's lock to open.
  bool get lockEnabled;

  Future<AppLockEnableResult> enableLock(String reason);

  /// True when the person proved who they are and the lock is now off.
  Future<bool> disableLock(String reason);

  /// Whether the person agreed to the assistant using a summary of their
  /// medicines. A failed read throws.
  Future<bool> aiConsentGiven();

  /// Takes the agreement back (throws on failure).
  Future<void> withdrawAiConsent();
}

/// The real source.
class DevicePrivacySource implements PrivacySource {
  const DevicePrivacySource();

  @override
  bool get lockEnabled => AppLockService.instance.enabled;

  @override
  Future<AppLockEnableResult> enableLock(String reason) =>
      AppLockService.instance.enable(reason);

  @override
  Future<bool> disableLock(String reason) =>
      AppLockService.instance.disable(reason);

  @override
  Future<bool> aiConsentGiven() => AiConsentService.instance.ensure();

  @override
  Future<void> withdrawAiConsent() => AiConsentService.instance.withdraw();
}
