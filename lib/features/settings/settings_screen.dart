import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/app_avatar.dart';
import '../community/community_gate_screen.dart';
import '../meds/allergies_screen.dart';
import '../onboarding/splash_screen.dart';
import 'about_screen.dart';
import 'accessibility_screen.dart';
import 'account_screen.dart';
import 'data_export_screen.dart';
import 'help_support_screen.dart';
import 'language_screen.dart';
import 'notifications_screen.dart';
import 'privacy_security_screen.dart';
import 'settings_data.dart';
import 'settings_parts.dart';
import 'subscription_screen.dart';

/// The Settings tab of the main shell: who is signed in, the menu of
/// preferences, account, support and legal pages, and Log out.
///
/// It is a tab, so it has no back arrow and no bottom bar of its own.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.emailOf,
    this.signOut,
    this.pageFor,
    this.signedOutPage,
  });

  /// For tests: the signed-in email (null = the real one).
  @visibleForTesting
  final String? Function()? emailOf;

  /// For tests: replaces the real sign out.
  @visibleForTesting
  final Future<void> Function()? signOut;

  /// For tests: the page a row opens (null = the real pages).
  @visibleForTesting
  final Widget Function(String id)? pageFor;

  /// For tests: the page shown after signing out (null = the splash screen).
  @visibleForTesting
  final Widget Function()? signedOutPage;

  /// The page of a menu row.
  Widget _pageOf(String id) {
    final custom = pageFor;
    if (custom != null) return custom(id);
    return switch (id) {
      'notifications' => const NotificationsScreen(),
      'language' => const LanguageScreen(),
      'subscription' => const SubscriptionScreen(),
      'privacySecurity' => const PrivacySecurityScreen(),
      'accessibility' => const AccessibilityScreen(),
      // The same Allergies page as in Meds: the selected profile's allergies.
      'allergies' => const AllergiesScreen(),
      'community' => const CommunityGateScreen(),
      'dataExport' => const DataExportScreen(),
      'helpSupport' => const HelpSupportScreen(),
      _ => const AboutScreen(),
    };
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
              key: const Key('settings-logout-cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                l10n.cancel,
                style: const TextStyle(color: AppColors.permissionsSecondary),
              ),
            ),
            TextButton(
              key: const Key('settings-logout-confirm'),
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
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await (signOut ?? AuthRepository.instance.signOut)();
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, l10n.settingsSignOutFailed);
      }
      return;
    }

    if (!context.mounted) return;
    // Back to the start: the splash screen sends a signed-out person to
    // onboarding.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => (signedOutPage ?? () => const SplashScreen())(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SettingsProfileCard(
                          email:
                              (emailOf ??
                              () => AuthRepository.instance.currentEmail)(),
                          onTap: () => _open(context, const AccountScreen()),
                        ),
                        const SizedBox(height: 24),
                        for (
                          var i = 0;
                          i < SettingsData.groups.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: 24),
                          SettingsGroupCard(
                            group: SettingsData.groups[i],
                            onItemTap: (item) =>
                                _open(context, _pageOf(item.id)),
                          ),
                        ],
                        const SizedBox(height: 32),
                        SettingsLogOutButton(
                          onTap: () => _confirmLogout(context),
                        ),
                        const SizedBox(height: 16),
                        const SettingsFooter(),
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

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'MedRemind',
                      style: TextStyle(
                        color: AppColors.assistantOnlineText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.settingsTitle,
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
    );
  }
}
