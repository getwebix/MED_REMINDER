import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../core/app_gate.dart';
import '../core/services/app_info_service.dart';

/// ============================================================
/// REMOTE CONFIG SERVICE
///
/// Fetches Firebase Remote Config values and keeps them cached. When Firebase
/// is unavailable the local defaults are used.
///
/// Usage:
///   await RemoteConfigService.instance.initialize();
///   if (RemoteConfigService.instance.aiAssistantEnabled) { ... }
/// ============================================================
class RemoteConfigService {
  // ─────────────────────────────────────────────────────────
  // Singleton
  // ─────────────────────────────────────────────────────────
  static final RemoteConfigService instance = RemoteConfigService._();
  RemoteConfigService._();

  late final FirebaseRemoteConfig _remoteConfig;
  bool _initialized = false;

  // ─────────────────────────────────────────────────────────
  // Parameter keys (must match the Firebase console)
  // ─────────────────────────────────────────────────────────
  static const String _kAiAssistantEnabled = 'ai_assistant_enabled';
  static const String _kMaxMedicationsPerProfile =
      'max_medications_per_profile';
  static const String _kDefaultReminderMinutes = 'default_reminder_minutes';
  static const String _kMinAppVersion = 'min_app_version';
  static const String _kMaintenanceMode = 'maintenance_mode';
  // M13 — legal versions + disclaimer (plan: terms_version, privacy_version,
  // disclaimer_text). min_app_version above is the plan's min_supported_version.
  static const String _kTermsVersion = 'terms_version';
  static const String _kPrivacyVersion = 'privacy_version';
  static const String _kDisclaimerText = 'disclaimer_text';
  // Where the full Terms of Service / Privacy Policy are published (https).
  static const String _kTermsUrl = 'terms_url';
  static const String _kPrivacyUrl = 'privacy_url';

  // ─────────────────────────────────────────────────────────
  // Default values (used when nothing could be fetched)
  // ─────────────────────────────────────────────────────────
  static const bool _defaultAiAssistantEnabled = false;
  static const int _defaultMaxMedicationsPerProfile = 50;
  static const int _defaultDefaultReminderMinutes = 30;
  static const String _defaultMinAppVersion = '1.0.0';
  static const bool _defaultMaintenanceMode = false;
  static const String _defaultTermsVersion = '1.0';
  static const String _defaultPrivacyVersion = '1.0';
  static const String _defaultDisclaimerText = '';
  static const String _defaultLegalUrl = '';

  // ─────────────────────────────────────────────────────────
  // Public Getters
  // ─────────────────────────────────────────────────────────
  bool get aiAssistantEnabled => _remoteConfig.getBool(_kAiAssistantEnabled);

  int get maxMedicationsPerProfile =>
      _remoteConfig.getInt(_kMaxMedicationsPerProfile);

  int get defaultReminderMinutes =>
      _remoteConfig.getInt(_kDefaultReminderMinutes);

  String get minAppVersion => _remoteConfig.getString(_kMinAppVersion);

  bool get maintenanceMode => _remoteConfig.getBool(_kMaintenanceMode);

  /// Current required Terms / Privacy versions (M13). Compare with
  /// users/{uid}.legal to decide whether to re-prompt acceptance.
  String get termsVersion => _remoteConfig.getString(_kTermsVersion);
  String get privacyVersion => _remoteConfig.getString(_kPrivacyVersion);

  /// Medical disclaimer text editable without an app release.
  /// Empty string -> callers should fall back to the bundled text.
  String get disclaimerText => _remoteConfig.getString(_kDisclaimerText);

  /// The address of the published Terms of Service / Privacy Policy (empty
  /// until it is set in Remote Config, or before Remote Config is ready).
  String get termsUrl =>
      _initialized ? _remoteConfig.getString(_kTermsUrl) : '';
  String get privacyUrl =>
      _initialized ? _remoteConfig.getString(_kPrivacyUrl) : '';

  /// Whether the app may be used right now (maintenance / force update).
  /// Fails open: if Remote Config was never initialized the app is allowed.
  AppGateStatus get gateStatus {
    if (!_initialized) return AppGateStatus.ok;
    return AppGate.evaluate(
      currentVersion: AppInfoService.instance.version,
      minVersion: minAppVersion,
      maintenanceMode: maintenanceMode,
    );
  }

  // ─────────────────────────────────────────────────────────
  // Initialize
  // ─────────────────────────────────────────────────────────
  /// Sets up Remote Config. The settings and defaults are local and fast. With
  /// [fetch] true (the default) it also fetches fresh values, which can take
  /// up to the 10 s fetch timeout; startup passes false and fetches later with
  /// [refresh] under a short limit (M20 step 3), so a missing network never
  /// delays the first screen.
  Future<void> initialize({bool fetch = true}) async {
    if (_initialized) return;

    _remoteConfig = FirebaseRemoteConfig.instance;

    await _setFetchInterval(_fetchInterval);

    await _remoteConfig.setDefaults({
      _kAiAssistantEnabled: _defaultAiAssistantEnabled,
      _kMaxMedicationsPerProfile: _defaultMaxMedicationsPerProfile,
      _kDefaultReminderMinutes: _defaultDefaultReminderMinutes,
      _kMinAppVersion: _defaultMinAppVersion,
      _kMaintenanceMode: _defaultMaintenanceMode,
      _kTermsVersion: _defaultTermsVersion,
      _kPrivacyVersion: _defaultPrivacyVersion,
      _kDisclaimerText: _defaultDisclaimerText,
      _kTermsUrl: _defaultLegalUrl,
      _kPrivacyUrl: _defaultLegalUrl,
    });

    // The values are readable from here on (defaults, or the last fetched
    // ones kept on the phone).
    _initialized = true;

    if (!fetch) return;

    try {
      await _remoteConfig.fetchAndActivate();
      debugPrint('✅ Remote Config: fetched and activated');
    } catch (e) {
      debugPrint('⚠️ Remote Config: fetch failed, using defaults — $e');
    }
  }

  // ─────────────────────────────────────────────────────────
  // Manual refresh
  // ─────────────────────────────────────────────────────────
  /// With [now] the one-hour minimum between fetches is skipped: used when the
  /// person presses "Try again" on the blocked screen.
  Future<void> refresh({bool now = false}) async {
    try {
      if (now) await _setFetchInterval(Duration.zero);
      await _remoteConfig.fetchAndActivate();
      debugPrint('✅ Remote Config: refreshed');
    } catch (e) {
      debugPrint('⚠️ Remote Config: refresh failed — $e');
    } finally {
      if (now && _initialized) await _setFetchInterval(_fetchInterval);
    }
  }

  static const Duration _fetchInterval = Duration(hours: 1);

  Future<void> _setFetchInterval(Duration interval) =>
      _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: interval,
        ),
      );
}
