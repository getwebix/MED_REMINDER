import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';

/// Shown after the store confirmed a purchase: which plan it was and a button
/// to go back to the app. The store sends the receipt itself, so no order
/// details are shown here.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({
    super.key,
    required this.planId,
    this.isAnnual = true,
    this.name,
    this.onStart,
  });

  /// The plan that was bought ('solo' or 'family').
  final String planId;

  /// Annual or monthly (only Solo has both).
  final bool isAnnual;

  /// For tests: the name to greet (null = the selected profile's name).
  @visibleForTesting
  final String? name;

  /// For tests: replaces going to the main shell.
  @visibleForTesting
  final VoidCallback? onStart;

  void _goToApp(BuildContext context) {
    if (onStart != null) {
      onStart!();
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MedRemindShell(initialIndex: 0)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = planId == 'family'
        ? l10n.upgradePlanFamilyName
        : l10n.upgradePlanSoloName;
    final greeted = name ?? ProfileController.instance.displayName;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(l10n),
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
                        _buildHeroCard(l10n, plan, greeted),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          key: const Key('payment-start'),
                          onPressed: () => _goToApp(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.formAccent,
                            foregroundColor: AppColors.surface,
                            minimumSize: const Size.fromHeight(56),
                            elevation: 6,
                            shadowColor: AppColors.reportGenerateShadow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.paymentStartPro,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.paymentUnlockNote,
                          key: const Key('payment-unlock-note'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.shareSecondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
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

  Widget _buildHeader(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.formAccent.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.permissionsBadgeBackground,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.paymentTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _buildHeroCard(AppLocalizations l10n, String plan, String name) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.permissionsCardShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.shareTileFill,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.formAccent, width: 3),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 40,
              color: AppColors.formAccent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.paymentProNowTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.paymentWelcome(plan, name),
            key: const Key('payment-welcome'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.shareSecondaryText,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
