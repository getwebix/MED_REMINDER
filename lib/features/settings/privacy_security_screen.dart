import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_lock_service.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_toggle_switch.dart';
import '../../widgets/legal_doc_sheet.dart';
import '../assistant/ai_consent_screen.dart';
import 'privacy_security_source.dart';

/// Settings → Privacy & Security: the app lock (this phone only), the
/// permission for the AI assistant, and the Privacy Policy and Terms.
///
/// Only things that exist are shown: there is no list of "devices signed in"
/// (the app has no way to know or to sign another device out) and no claim
/// about how the data is encrypted.
class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({
    super.key,
    this.source,
    this.consentPage,
    this.showLegal,
  });

  /// Where the lock and the assistant permission live (null = the real one).
  final PrivacySource? source;

  /// For tests: the page that asks for the assistant permission (null = the
  /// consent screen).
  @visibleForTesting
  final Widget Function()? consentPage;

  /// For tests: opens a legal text ('privacy' or 'terms') (null = the real
  /// sheet).
  @visibleForTesting
  final void Function(BuildContext context, String id)? showLegal;

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  late final PrivacySource _source =
      widget.source ?? const DevicePrivacySource();

  late bool _lockOn = _source.lockEnabled;

  /// null while the saved choice is being read.
  bool? _aiConsent;

  @override
  void initState() {
    super.initState();
    _loadAiConsent();
  }

  Future<void> _loadAiConsent() async {
    bool given;
    try {
      given = await _source.aiConsentGiven();
    } catch (_) {
      // Not known: treated as not given (the assistant stays off).
      given = false;
    }
    if (mounted) setState(() => _aiConsent = given);
  }

  /// Turning the assistant on shows the consent screen; turning it off takes
  /// the permission back.
  Future<void> _toggleAi(bool value) async {
    final l10n = AppLocalizations.of(context);
    if (value) {
      final agreed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) =>
              (widget.consentPage ?? () => const AiConsentScreen())(),
        ),
      );
      if (!mounted) return;
      setState(() => _aiConsent = agreed == true);
    } else {
      try {
        await _source.withdrawAiConsent();
        if (!mounted) return;
        setState(() => _aiConsent = false);
        _showMessage(l10n.aiSettingWithdrawn);
      } catch (_) {
        if (mounted) _showMessage(l10n.aiConsentSaveFailed);
      }
    }
  }

  /// Turns the app lock on or off. Both directions ask the person to prove who
  /// they are first; if that fails the switch stays where it was.
  Future<void> _toggleLock(bool value) async {
    final l10n = AppLocalizations.of(context);

    if (value) {
      final result = await _source.enableLock(l10n.appLockReasonEnable);
      if (!mounted) return;
      switch (result) {
        case AppLockEnableResult.enabled:
          setState(() => _lockOn = true);
        case AppLockEnableResult.unsupported:
          _showMessage(l10n.appLockUnsupported);
        case AppLockEnableResult.failed:
          _showMessage(l10n.appLockNotVerified);
      }
    } else {
      final ok = await _source.disableLock(l10n.appLockReasonDisable);
      if (!mounted) return;
      if (ok) {
        setState(() => _lockOn = false);
      } else {
        _showMessage(l10n.appLockNotVerified);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openLegal(String id) {
    (widget.showLegal ?? (c, i) => LegalDocSheet.show(c, i))(context, id);
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.headerDark,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 10),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.surface,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        l10n.privTitle,
                        style: const TextStyle(
                          color: AppColors.surface,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const AppAvatar(
                      size: 32,
                      ringColor: AppColors.surface,
                      ringWidth: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _card(
                          child: _switchRow(
                            switchKey: const Key('privacy-lock-switch'),
                            icon: Icons.fingerprint_rounded,
                            title: l10n.privAppLockTitle,
                            subtitle: l10n.privAppLockSubtitle,
                            value: _lockOn,
                            onChanged: _toggleLock,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _card(
                          child: _switchRow(
                            switchKey: const Key('ai-consent-switch'),
                            icon: Icons.auto_awesome_rounded,
                            title: l10n.aiSettingTitle,
                            subtitle: l10n.aiSettingSubtitle,
                            value: _aiConsent ?? false,
                            onChanged: (v) {
                              if (_aiConsent != null) _toggleAi(v);
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        _card(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _linkRow(
                                key: const Key('privacy-policy'),
                                icon: Icons.verified_user_rounded,
                                title: l10n.privPolicy,
                                onTap: () => _openLegal('privacy'),
                              ),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                indent: 16,
                                endIndent: 16,
                                color: AppColors.reportSurfaceContainer,
                              ),
                              _linkRow(
                                key: const Key('privacy-terms'),
                                icon: Icons.description_outlined,
                                title: l10n.privTerms,
                                onTap: () => _openLegal('terms'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 4,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.permissionsChipFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 22, color: AppColors.formAccent),
    );
  }

  Widget _switchRow({
    required Key switchKey,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        _iconBox(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.permissionsHeader,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.permissionsSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AppToggleSwitch(
          key: switchKey,
          value: value,
          onChanged: onChanged,
          label: title,
        ),
      ],
    );
  }

  Widget _linkRow({
    required Key key,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: AppColors.permissionsSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.permissionsHeader,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.permissionsSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.permissionsCardShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
