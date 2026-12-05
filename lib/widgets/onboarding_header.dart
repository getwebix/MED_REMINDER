import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../l10n/app_localizations.dart';

/// The header shared by the setup screens: brand, Back and Skip, and the step
/// progress.
///
/// ```dart
/// OnboardingHeader(
///   step: 1,
///   totalSteps: 3,
///   onBack: () => Navigator.of(context).maybePop(),
///   onSkip: () { ... },
/// )
/// ```
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.onBack,
    required this.onSkip,
  });

  final int step;
  final int totalSteps;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const _BrandRow(),
        const SizedBox(height: 8),
        _NavigationRow(onBack: onBack, onSkip: onSkip),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 6,
            backgroundColor: AppColors.barEmpty,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.formAccent,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.obStepOf(step, totalSteps),
          key: const Key('onboarding-step'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.fieldHint,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// The real logo and the app name.
class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/images/med_reminder_logo.png',
          width: 38,
          height: 38,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.formAccent,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.health_and_safety,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'MedRemind',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Back and Skip.
class _NavigationRow extends StatelessWidget {
  const _NavigationRow({required this.onBack, required this.onSkip});

  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          key: const Key('onboarding-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
          style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
          icon: const Icon(
            Icons.arrow_back,
            size: 22,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        TextButton(
          key: const Key('onboarding-skip'),
          onPressed: onSkip,
          style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
          child: Text(
            l10n.obSkip,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.formAccent,
            ),
          ),
        ),
      ],
    );
  }
}
