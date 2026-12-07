import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/remote_config_service.dart';
import '../../core/app_gate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/app_info_service.dart';
import '../../l10n/app_localizations.dart';
import 'splash_screen.dart';

/// ============================================================
/// APP BLOCKED SCREEN (M13)
///
/// Full-screen, non-dismissible screen shown from the splash when
/// Remote Config says the app must not be used:
///   - [AppGateStatus.updateRequired] -> installed version is older
///     than `min_app_version`; button opens the store listing.
///   - [AppGateStatus.maintenance]    -> `maintenance_mode` is on;
///     "Try again" re-fetches config and returns to the splash if
///     the gate is open again.
///
/// Reminders already scheduled on the device keep ringing — this
/// screen only blocks the UI.
/// ============================================================
class AppBlockedScreen extends StatefulWidget {
  const AppBlockedScreen({
    super.key,
    required this.status,
    this.openStore,
    this.recheck,
  }) : assert(status != AppGateStatus.ok);

  final AppGateStatus status;

  /// For tests: opens the store, false when it could not.
  @visibleForTesting
  final Future<bool> Function()? openStore;

  /// For tests: asks the server again and returns the gate.
  @visibleForTesting
  final Future<AppGateStatus> Function()? recheck;

  @override
  State<AppBlockedScreen> createState() => _AppBlockedScreenState();
}

class _AppBlockedScreenState extends State<AppBlockedScreen> {
  bool _busy = false;

  bool get _isUpdate => widget.status == AppGateStatus.updateRequired;

  /// The Play Store page of this app. There is no App Store id yet, so on iOS
  /// the person is told to open the store themselves.
  Future<bool> _launchStore() async {
    final pkg = AppInfoService.instance.packageName;
    if (defaultTargetPlatform == TargetPlatform.iOS || pkg.isEmpty) {
      return false;
    }
    return launchUrl(
      Uri.parse('https://play.google.com/store/apps/details?id=$pkg'),
      mode: LaunchMode.externalApplication,
    );
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openStore() async {
    var opened = false;
    try {
      opened = await (widget.openStore ?? _launchStore)();
    } catch (e) {
      debugPrint('AppBlockedScreen: could not open store — ${e.runtimeType}');
    }
    if (!opened && mounted) {
      _say(AppLocalizations.of(context).appBlockedStoreError);
    }
  }

  Future<AppGateStatus> _askServer() async {
    await RemoteConfigService.instance.refresh(now: true);
    return RemoteConfigService.instance.gateStatus;
  }

  Future<void> _retry() async {
    if (_busy) return;
    setState(() => _busy = true);
    var gate = widget.status;
    try {
      gate = await (widget.recheck ?? _askServer)().timeout(
        const Duration(seconds: 15),
      );
    } catch (e) {
      debugPrint('AppBlockedScreen: check failed — ${e.runtimeType}');
    }
    if (!mounted) return;
    if (gate == AppGateStatus.ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
      );
    } else {
      setState(() => _busy = false);
      _say(AppLocalizations.of(context).appBlockedStillBlocked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isUpdate
                          ? Icons.system_update_rounded
                          : Icons.construction_rounded,
                      size: 72,
                      color: AppColors.brandTeal,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isUpdate
                          ? l10n.appBlockedUpdateTitle
                          : l10n.appBlockedMaintenanceTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.permissionsHeader,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isUpdate
                          ? l10n.appBlockedUpdateBody
                          : l10n.appBlockedMaintenanceBody,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.shareSecondaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: double.infinity,
                        minHeight: 52,
                      ),
                      child: ElevatedButton(
                        onPressed: _busy
                            ? null
                            : (_isUpdate ? _openStore : _retry),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandTeal,
                          foregroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _busy && !_isUpdate
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.surface,
                                ),
                              )
                            : Text(
                                _isUpdate
                                    ? l10n.appBlockedUpdateButton
                                    : l10n.appBlockedRetryButton,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    // The minimum version can be lowered again on the server.
                    if (_isUpdate) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _retry,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(l10n.appBlockedRetryButton),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
