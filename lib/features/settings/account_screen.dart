import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/profile_photo_picker.dart';
import '../onboarding/splash_screen.dart';
import 'account_parts.dart';
import 'account_source.dart';
import 'data_export_screen.dart';

/// Settings → Account: the person's name and sign-in email, the ways they sign
/// in, Log out, and account deletion (scheduled with a grace period, so it can
/// still be cancelled).
///
/// It is reached from the profile card of Settings, so it has a back arrow and
/// no bottom bar.
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    this.source,
    this.changePhoto,
    this.exportPage,
    this.signedOutPage,
  });

  /// Where the data comes from (null = the real one).
  final AccountSource? source;

  /// For tests: replaces the real photo picker.
  @visibleForTesting
  final Future<void> Function(BuildContext context)? changePhoto;

  /// For tests: the page the export links open (null = Data Export).
  @visibleForTesting
  final Widget Function()? exportPage;

  /// For tests: the page shown after logging out (null = the splash screen).
  @visibleForTesting
  final Widget Function()? signedOutPage;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AccountSource _source =
      widget.source ?? const FirebaseAccountSource();
  late final TextEditingController _nameController;

  /// The name as it is saved (the field may hold something newer).
  late String _savedName;

  String? _nameError;
  bool _saving = false;
  bool _deleting = false;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _savedName = _source.name;
    _nameController = TextEditingController(text: _savedName);
    _source.refreshDeletion();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _changed => _nameController.text.trim() != _savedName;

  void _show(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: error
              ? AppColors.permissionsErrorText
              : AppColors.formAccent,
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: AppColors.surface,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.surface),
                ),
              ),
            ],
          ),
        ),
      );
  }

  Future<void> _changePhoto() async {
    await (widget.changePhoto ?? showProfilePhotoPicker)(context);
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.accNameEmpty);
      return;
    }

    setState(() {
      _saving = true;
      _nameError = null;
    });
    try {
      await _source.saveName(name);
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      setState(() => _savedName = name);
      _show(l10n.accSaved);
    } catch (_) {
      if (mounted) _show(l10n.accSaveFailed, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context);
    final email = (_source.email ?? '').trim();
    if (email.isEmpty) {
      _show(l10n.accNoEmail, error: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          l10n.accResetTitle,
          style: const TextStyle(
            color: AppColors.permissionsHeader,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.accResetBody(email),
          style: const TextStyle(color: AppColors.permissionsSecondary),
        ),
        actions: [
          TextButton(
            key: const Key('account-reset-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: AppColors.permissionsSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            key: const Key('account-reset-send'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.accSendLink,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _source.sendPasswordReset(email);
      if (mounted) _show(l10n.accResetSent(email));
    } catch (_) {
      if (mounted) _show(l10n.accResetFailed, error: true);
    }
  }

  void _openExport() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => (widget.exportPage ?? () => const DataExportScreen())(),
      ),
    );
  }

  /// Asks for the last confirmation, then schedules the deletion (nothing is
  /// deleted yet; it can be cancelled during the grace period).
  Future<void> _openDeleteSheet() async {
    if (_deleting) return;

    final summary = await _source.loadDeletionSummary();
    if (!mounted) return;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.allergyScrim,
      builder: (sheetContext) => DeleteAccountSheet(
        summary: summary,
        onManageSubscription: _openStore,
        onExport: () {
          Navigator.of(sheetContext).pop(false);
          _openExport();
        },
        onDelete: () => Navigator.of(sheetContext).pop(true),
        onKeep: () => Navigator.of(sheetContext).pop(false),
      ),
    );
    if (confirmed != true || !mounted) return;

    final l10n = AppLocalizations.of(context);
    setState(() => _deleting = true);
    try {
      await _source.requestDeletion();
      if (mounted) _show(l10n.accountDeleteRequested);
    } catch (_) {
      if (mounted) _show(l10n.accountDeleteFailed, error: true);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  /// Deleting the account does not cancel a store subscription: this opens
  /// the store page where it can be cancelled.
  Future<void> _openStore() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _source.openStore();
    } catch (_) {
      if (mounted) _show(l10n.subManageFailed, error: true);
    }
  }

  Future<void> _cancelDeletion() async {
    if (_deleting) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _deleting = true);
    try {
      await _source.cancelDeletion();
      if (mounted) _show(l10n.accountDeleteCancelled);
    } catch (_) {
      if (mounted) _show(l10n.accountDeleteFailed, error: true);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          l10n.settingsLogoutTitle,
          style: const TextStyle(
            color: AppColors.permissionsHeader,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.settingsLogoutMessage,
          style: const TextStyle(color: AppColors.permissionsSecondary),
        ),
        actions: [
          TextButton(
            key: const Key('account-signout-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: AppColors.permissionsSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            key: const Key('account-signout-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.settingsLogOut,
              style: const TextStyle(
                color: AppColors.permissionsErrorText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _signingOut = true);
    try {
      await _source.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) =>
              (widget.signedOutPage ?? () => const SplashScreen())(),
        ),
        (route) => false,
      );
    } catch (_) {
      if (mounted) _show(l10n.settingsSignOutFailed, error: true);
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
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
            color: AppColors.permissionsHeader,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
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
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        l10n.accTitle,
                        style: const TextStyle(
                          color: AppColors.surface,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AccountProfileCard(
                          name: _savedName,
                          email: _source.email,
                          onChangePhoto: _changePhoto,
                        ),
                        const SizedBox(height: 16),
                        AccountInfoSection(
                          nameController: _nameController,
                          email: _source.email,
                          emailVerified: _source.emailVerified,
                          nameError: _nameError,
                          onNameChanged: (_) =>
                              setState(() => _nameError = null),
                        ),
                        const SizedBox(height: 16),
                        AccountSecuritySection(
                          methods: _source.methods,
                          onChangePassword: _changePassword,
                        ),
                        const SizedBox(height: 12),
                        AccountSaveButton(
                          saving: _saving,
                          enabled: _changed,
                          onTap: _save,
                        ),
                        const SizedBox(height: 12),
                        AccountSignOutButton(
                          busy: _signingOut,
                          onTap: _signOut,
                        ),
                        const SizedBox(height: 12),
                        ValueListenableBuilder(
                          valueListenable: _source.deletionStatus,
                          builder: (context, status, _) => AccountDangerZone(
                            status: status,
                            busy: _deleting,
                            onDelete: _openDeleteSheet,
                            onCancelDeletion: _cancelDeletion,
                            onExport: _openExport,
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
    );
  }
}
