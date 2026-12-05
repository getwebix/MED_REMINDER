import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/setup_flow.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/onboarding_header.dart';
import 'invite_member_screen.dart';
import 'join_screen.dart';

/// Profile setup, step 3 of 3: connect the family.
///
/// Nothing is sent from here. Each choice opens the real screen: the Invite
/// screen (the owner gets a code to give to the person) or Join with a code
/// (the person has a code from someone else). Both can also be done later
/// from Profiles, and finishing (or skipping) ends the first-time setup.
///
/// [onFinish], [openInvite] and [openJoin] are for tests.
class FamilySetupScreen extends StatelessWidget {
  const FamilySetupScreen({
    super.key,
    this.onFinish,
    this.openInvite,
    this.openJoin,
  });

  /// Ends the setup (null = mark it done and open the app).
  final VoidCallback? onFinish;

  final VoidCallback? openInvite;
  final VoidCallback? openJoin;

  void _finish(BuildContext context) {
    final callback = onFinish;
    if (callback != null) {
      callback();
      return;
    }
    // First-time setup finished: it must not show again.
    final uid = AuthRepository.instance.currentUid;
    if (uid != null) SetupFlow.clear(uid);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MedRemindShell()),
      (route) => false,
    );
  }

  void _push(BuildContext context, VoidCallback? override, Widget screen) {
    if (override != null) {
      override();
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final image = (screenHeight * 0.22).clamp(120.0, 260.0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OnboardingHeader(
                    step: 3,
                    totalSteps: 3,
                    onBack: () => Navigator.of(context).maybePop(),
                    onSkip: () => _finish(context),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                'assets/images/family_main.png',
                                width: image,
                                height: image,
                                fit: BoxFit.cover,
                                cacheWidth: 600,
                                excludeFromSemantics: true,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: image,
                                      height: image,
                                      color: AppColors.primaryLight,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.family_restroom_rounded,
                                        size: 64,
                                        color: AppColors.formAccent,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.fsTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.fsSubtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: AppColors.formSubtitle,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _ActionCard(
                            key: const Key('fs-invite'),
                            icon: Icons.person_add_alt_1_rounded,
                            title: l10n.fsInviteTitle,
                            subtitle: l10n.fsInviteSub,
                            onTap: () => _push(
                              context,
                              openInvite,
                              const InviteMemberScreen(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ActionCard(
                            key: const Key('fs-join'),
                            icon: Icons.vpn_key_outlined,
                            title: l10n.profilesJoin,
                            subtitle: l10n.profilesJoinSub,
                            onTap: () =>
                                _push(context, openJoin, const JoinScreen()),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomButton.classic(
                    label: l10n.fsFinish,
                    trailingIcon: Icons.check_rounded,
                    radius: 16,
                    elevation: 0,
                    onPressed: () => _finish(context),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice: icon, title, one line of help.
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.outline),
                ),
                child: Icon(icon, size: 24, color: AppColors.formAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.formSubtitle,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.fieldHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
