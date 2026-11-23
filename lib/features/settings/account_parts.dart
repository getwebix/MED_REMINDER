import 'package:flutter/material.dart';

import '../../core/account_deletion_policy.dart';
import '../../core/account_deletion_summary.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/social_icons.dart';
import 'account_source.dart';

const _cardShadow = [
  BoxShadow(
    color: AppColors.permissionsCardShadow,
    blurRadius: 20,
    offset: Offset(0, 4),
  ),
];

/// A white card with the soft shadow shared by this screen.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _cardShadow,
      ),
      child: child,
    );
  }
}

/// A small heading above a card.
class AccountSectionLabel extends StatelessWidget {
  const AccountSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.permissionsHeader,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// The picture, name and email at the top; the picture can be changed.
class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({
    super.key,
    required this.name,
    required this.email,
    required this.onChangePhoto,
  });

  final String name;

  /// Null or empty: "no email on file".
  final String? email;
  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = (email ?? '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _cardShadow,
      ),
      child: Column(
        children: [
          GestureDetector(
            key: const Key('account-photo'),
            onTap: onChangePhoto,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const AppAvatar(size: 72),
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.permissionsHeader,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_camera_rounded,
                      color: AppColors.surface,
                      size: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            key: const Key('account-name-title'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            address.isEmpty ? l10n.accNoEmail : address,
            key: const Key('account-email-title'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onChangePhoto,
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(
              l10n.accChangePhoto,
              style: const TextStyle(
                color: AppColors.permissionsGreenDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The name field (editable) and the email (read only, with its real
/// verification state).
class AccountInfoSection extends StatelessWidget {
  const AccountInfoSection({
    super.key,
    required this.nameController,
    required this.email,
    required this.emailVerified,
    required this.nameError,
    required this.onNameChanged,
  });

  final TextEditingController nameController;
  final String? email;
  final bool emailVerified;
  final String? nameError;
  final ValueChanged<String> onNameChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = (email ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSectionLabel(l10n.accProfileInfo),
        AccountCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _label(l10n.accFullName),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('account-name-field'),
                        controller: nameController,
                        onChanged: onNameChanged,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(
                          color: AppColors.permissionsHeader,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 20,
                      color: AppColors.permissionsSecondary,
                    ),
                  ],
                ),
              ),
              if (nameError != null) ...[
                const SizedBox(height: 6),
                Text(
                  nameError!,
                  key: const Key('account-name-error'),
                  style: const TextStyle(
                    color: AppColors.permissionsErrorText,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _label(l10n.accEmail)),
                  if (address.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Icon(
                      emailVerified
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      size: 14,
                      color: emailVerified
                          ? AppColors.permissionsGreenDark
                          : AppColors.permissionsSecondary,
                    ),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: Text(
                        emailVerified ? l10n.accVerified : l10n.accNotVerified,
                        key: const Key('account-email-state'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: emailVerified
                              ? AppColors.permissionsGreenDark
                              : AppColors.permissionsSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  address.isEmpty ? l10n.accNoEmail : address,
                  key: const Key('account-email-field'),
                  style: const TextStyle(
                    color: AppColors.permissionsHeader,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.permissionsHeader,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );
}

/// The ways of signing in that the account really has, and Change password
/// (only when a password is one of them).
class AccountSecuritySection extends StatelessWidget {
  const AccountSecuritySection({
    super.key,
    required this.methods,
    required this.onChangePassword,
  });

  final Set<SignInMethod> methods;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <Widget>[
      if (methods.contains(SignInMethod.password)) _passwordRow(l10n),
      for (final method in SignInMethod.values)
        if (methods.contains(method)) _methodRow(l10n, method),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSectionLabel(l10n.accSecurity),
        AccountCard(
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.reportChipHigh,
                    ),
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _box(Widget child) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: AppColors.permissionsChipFill,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(child: child),
  );

  Widget _passwordRow(AppLocalizations l10n) {
    return InkWell(
      key: const Key('account-change-password'),
      onTap: onChangePassword,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            _box(
              const Icon(
                Icons.lock_rounded,
                size: 20,
                color: AppColors.permissionsSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.accChangePassword,
                    style: const TextStyle(
                      color: AppColors.permissionsHeader,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.accChangePasswordHint,
                    style: const TextStyle(
                      color: AppColors.permissionsSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: AppColors.permissionsSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodRow(AppLocalizations l10n, SignInMethod method) {
    final (title, logo) = switch (method) {
      SignInMethod.password => (
        l10n.accMethodPassword,
        const Icon(
          Icons.mail_outline_rounded,
          size: 20,
          color: AppColors.permissionsSecondary,
        ),
      ),
      SignInMethod.google => ('Google', const GoogleLogo(size: 20)),
      SignInMethod.apple => (
        'Apple',
        const AppleLogo(size: 20, color: AppColors.permissionsHeader),
      ),
    };

    return Row(
      key: Key('account-method-${method.name}'),
      children: [
        _box(logo),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.permissionsChipFill,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_rounded,
                size: 13,
                color: AppColors.permissionsGreenDark,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.accMethodInUse,
                style: const TextStyle(
                  color: AppColors.permissionsGreenDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The green Save button (disabled when there is nothing to save).
class AccountSaveButton extends StatelessWidget {
  const AccountSaveButton({
    super.key,
    required this.saving,
    required this.enabled,
    required this.onTap,
  });

  final bool saving;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = enabled && !saving;

    return Material(
      color: active ? AppColors.formAccent : AppColors.permissionsInactiveFill,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('account-save'),
        onTap: active ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (saving)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.surface,
                      strokeWidth: 2,
                    ),
                  )
                else
                  Icon(
                    Icons.save_rounded,
                    size: 20,
                    color: active
                        ? AppColors.surface
                        : AppColors.permissionsSecondary,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    saving ? l10n.accSaving : l10n.accSave,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: active
                          ? AppColors.surface
                          : AppColors.permissionsSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The white Log out button.
class AccountSignOutButton extends StatelessWidget {
  const AccountSignOutButton({
    super.key,
    required this.busy,
    required this.onTap,
  });

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('account-signout'),
        onTap: busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.permissionsHeader,
                      strokeWidth: 2,
                    ),
                  )
                else
                  const Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: AppColors.permissionsHeader,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context).settingsLogOut,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.permissionsHeader,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Account deletion: the Delete button, or (once it is scheduled) how long is
/// left and the way to cancel it.
class AccountDangerZone extends StatelessWidget {
  const AccountDangerZone({
    super.key,
    required this.status,
    required this.busy,
    required this.onDelete,
    required this.onCancelDeletion,
    required this.onExport,
  });

  final DeletionStatus status;
  final bool busy;
  final VoidCallback onDelete;
  final VoidCallback onCancelDeletion;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return status.isPending ? _pending(context) : _delete(context);
  }

  Widget _pending(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = status.phase == DeletionPhase.due
        ? l10n.accountDeleteDueBody
        : l10n.accountDeleteScheduledBody(status.daysLeft);

    return AccountCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.permissionsErrorIcon,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.accountDeleteScheduledTitle,
                  style: const TextStyle(
                    color: AppColors.permissionsErrorIcon,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            key: const Key('account-deletion-body'),
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: AppColors.formAccent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('account-deletion-cancel'),
              onTap: busy ? null : onCancelDeletion,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(
                  child: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.surface,
                            strokeWidth: 2,
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            l10n.accountDeleteCancel,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.surface,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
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

  Widget _delete(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AccountCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.permissionsErrorIcon,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.accDeletion,
                  style: const TextStyle(
                    color: AppColors.permissionsErrorIcon,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: TextButton.icon(
                  key: const Key('account-export'),
                  onPressed: onExport,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(
                    Icons.download_rounded,
                    size: 16,
                    color: AppColors.permissionsSecondary,
                  ),
                  label: Text(
                    l10n.accExportData,
                    style: const TextStyle(
                      color: AppColors.permissionsSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.permissionsErrorContainer),
            ),
            child: Material(
              color: AppColors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: const Key('account-delete'),
                onTap: busy ? null : onDelete,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (busy)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.permissionsErrorIcon,
                              strokeWidth: 2,
                            ),
                          )
                        else
                          const Icon(
                            Icons.delete_forever_rounded,
                            size: 20,
                            color: AppColors.permissionsErrorIcon,
                          ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            l10n.accountDeleteButton,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.permissionsErrorIcon,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.accountDeleteFooter,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// The bottom sheet that explains what deleting the account does and asks
/// for the last confirmation. Nothing is deleted at once: the deletion is
/// scheduled and can be cancelled during the grace period.
class DeleteAccountSheet extends StatelessWidget {
  const DeleteAccountSheet({
    super.key,
    required this.summary,
    required this.onManageSubscription,
    required this.onExport,
    required this.onDelete,
    required this.onKeep,
  });

  final DeletionSummary? summary;
  final VoidCallback onManageSubscription;
  final VoidCallback onExport;
  final VoidCallback onDelete;
  final VoidCallback onKeep;

  Widget _summaryBox(AppLocalizations l10n, DeletionSummary s) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.permissionsErrorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.accountDeleteSummaryTitle,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final p in s.owned) ...[
            const SizedBox(height: 6),
            Text(
              p.otherMembers > 0
                  ? '• ${p.name} — '
                        '${l10n.accountDeleteOthersLose(p.otherMembers)}'
                  : '• ${p.name}',
              style: const TextStyle(
                color: AppColors.permissionsHeader,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ],
          if (s.memberOf > 0) ...[
            const SizedBox(height: 8),
            Text(
              l10n.accountDeleteMemberOf(s.memberOf),
              style: const TextStyle(
                color: AppColors.permissionsSecondary,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _wideButton({
    required Key key,
    required Color color,
    required Color textColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: key,
        onTap: onTap,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = summary;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: AppColors.permissionsHeaderShadow,
                blurRadius: 32,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.permissionsErrorContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.report_rounded,
                  color: AppColors.permissionsErrorIcon,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.accountDeleteSheetTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.permissionsHeader,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.accountDeleteSheetBody(AccountDeletionPolicy.graceDays),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.permissionsSecondary,
                  fontSize: 14,
                ),
              ),
              if (s != null && (s.owned.isNotEmpty || s.memberOf > 0)) ...[
                const SizedBox(height: 14),
                _summaryBox(l10n, s),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_edu_rounded,
                      color: AppColors.permissionsSecondary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.accountDeleteExportTitle,
                            style: const TextStyle(
                              color: AppColors.permissionsHeader,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.accountDeleteExportHint,
                            style: const TextStyle(
                              color: AppColors.permissionsSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        key: const Key('delete-sheet-export'),
                        onTap: onExport,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 48,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                l10n.accountDeleteExportButton,
                                style: const TextStyle(
                                  color: AppColors.permissionsSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.permissionsSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.accountDeleteSubscriptionNote,
                      style: const TextStyle(
                        color: AppColors.permissionsSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('delete-sheet-store'),
                  onPressed: onManageSubscription,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(l10n.accountDeleteSubscriptionButton),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: _wideButton(
                  key: const Key('delete-sheet-confirm'),
                  color: AppColors.permissionsErrorIcon,
                  textColor: AppColors.surface,
                  label: l10n.accountDeleteConfirm,
                  onTap: onDelete,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _wideButton(
                  key: const Key('delete-sheet-keep'),
                  color: AppColors.permissionsChipFill,
                  textColor: AppColors.permissionsHeader,
                  label: l10n.accountDeleteKeep,
                  onTap: onKeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
