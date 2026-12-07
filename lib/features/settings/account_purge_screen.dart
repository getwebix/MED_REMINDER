import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/account_deletion_service.dart';
import '../../core/services/account_purge_service.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/auth_repository.dart';
import '../onboarding/splash_screen.dart';

/// Shown right after sign-in when the 7-day wait of an account deletion is
/// over. It runs the deletion, then returns to the start screen. This plan has
/// no server, so the deletion can only run while the app is open.
///
/// States: running, done (signed out, back to the start), needs a fresh
/// sign-in, or failed (try again). The person can always cancel the deletion
/// instead.
class AccountPurgeScreen extends StatefulWidget {
  const AccountPurgeScreen({
    super.key,
    this.run,
    this.cancel,
    this.signOut,
    this.startPage,
    this.appPage,
  });

  /// For tests: replaces the real deletion.
  @visibleForTesting
  final Future<PurgeOutcome> Function()? run;

  /// For tests: replaces cancelling the deletion.
  @visibleForTesting
  final Future<void> Function()? cancel;

  /// For tests: replaces signing out.
  @visibleForTesting
  final Future<void> Function()? signOut;

  /// For tests: the page for "back to the start" / "open the app".
  @visibleForTesting
  final Widget Function()? startPage;

  @visibleForTesting
  final Widget Function()? appPage;

  @override
  State<AccountPurgeScreen> createState() => _AccountPurgeScreenState();
}

enum _View { running, needsLogin, failed, loginRemains }

class _AccountPurgeScreenState extends State<AccountPurgeScreen> {
  _View _view = _View.running;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() => _view = _View.running);
    PurgeOutcome outcome;
    try {
      outcome = await (widget.run ?? AccountPurgeService.instance.run)();
    } catch (e) {
      debugPrint('Purge failed (${e.runtimeType})');
      outcome = PurgeOutcome.failed;
    }
    if (!mounted) return;

    switch (outcome) {
      case PurgeOutcome.done:
        _goToStart();
      case PurgeOutcome.notDue:
        // Cancelled elsewhere or clock changed: just open the app.
        _goToApp();
      case PurgeOutcome.needsRecentLogin:
        setState(() => _view = _View.needsLogin);
      case PurgeOutcome.loginRemains:
        setState(() => _view = _View.loginRemains);
      case PurgeOutcome.failed:
        setState(() => _view = _View.failed);
    }
  }

  void _goToStart() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => (widget.startPage ?? () => const SplashScreen())(),
      ),
      (route) => false,
    );
  }

  void _goToApp() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => (widget.appPage ?? () => const MedRemindShell())(),
      ),
      (route) => false,
    );
  }

  Future<void> _loginAgain() async {
    setState(() => _busy = true);
    try {
      await (widget.signOut ?? AuthRepository.instance.signOut)();
    } catch (_) {}
    if (mounted) _goToStart();
  }

  Future<void> _cancelDeletion() async {
    setState(() => _busy = true);
    try {
      await (widget.cancel ?? AccountDeletionService.instance.cancel)();
      if (mounted) _goToApp();
    } catch (e) {
      debugPrint('Cancel deletion failed: $e');
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).accountDeleteFailed),
          ),
        );
      }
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_view == _View.running) ...[
                        const CircularProgressIndicator(
                          key: Key('purge-running'),
                          color: AppColors.formAccent,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.accountPurgeRunning,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.permissionsHeader,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.accountPurgeRunningHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.permissionsSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ] else if (_view == _View.loginRemains) ...[
                        Text(
                          l10n.accountPurgeLoginRemains,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.permissionsHeader,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _button(
                          key: const Key('purge-close'),
                          label: MaterialLocalizations.of(context)
                              .okButtonLabel,
                          color: AppColors.permissionsChipFill,
                          textColor: AppColors.permissionsHeader,
                          onTap: _goToStart,
                        ),
                      ] else ...[
                        const Icon(
                          Icons.shield_outlined,
                          size: 48,
                          color: AppColors.permissionsErrorIcon,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _view == _View.needsLogin
                              ? l10n.accountPurgeNeedsLogin
                              : l10n.accountPurgeFailed,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.permissionsHeader,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _button(
                          key: const Key('purge-primary'),
                          label: _view == _View.needsLogin
                              ? l10n.accountPurgeLoginButton
                              : l10n.accountPurgeRetry,
                          color: AppColors.permissionsErrorIcon,
                          textColor: AppColors.surface,
                          onTap: _view == _View.needsLogin ? _loginAgain : _run,
                        ),
                        const SizedBox(height: 10),
                        _button(
                          key: const Key('purge-cancel'),
                          label: l10n.accountDeleteCancel,
                          color: AppColors.permissionsChipFill,
                          textColor: AppColors.permissionsHeader,
                          onTap: _cancelDeletion,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button({
    required Key key,
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: key,
        onTap: _busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
