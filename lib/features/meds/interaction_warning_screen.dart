import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'interaction_warning_data.dart';

/// Shown while a medicine is being added when it is already in the profile
/// (a duplicate) or has a known interaction with a medicine the profile takes.
///
/// The person reads who and why, then chooses: go back, or go on anyway. The
/// choice is returned as an [InteractionWarningAction] (closing the screen
/// without choosing returns null, which the caller treats as going back).
///
/// The check behind it covers only some known interactions, and the screen
/// says so: no warning is not a guarantee of safety.
class InteractionWarningScreen extends StatelessWidget {
  const InteractionWarningScreen({super.key, required this.data});

  final InteractionWarningData data;

  bool get _isDuplicate => data.kind == InteractionWarningKind.duplicate;
  bool get _isAllergy => data.kind == InteractionWarningKind.allergy;

  /// Duplicates and allergies have no severity badge (an allergy is always
  /// shown as serious).
  bool get _hasBadge => data.kind == InteractionWarningKind.interaction;

  void _close(BuildContext context, InteractionWarningAction action) {
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.surface,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: _buildCard(context, l10n),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.interactionWarningHeaderShadow,
            blurRadius: 8,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                IconButton(
                  key: const Key('warn-close'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.reportPrimary,
                    size: 24,
                  ),
                ),
                Expanded(
                  child: Text(
                    switch (data.kind) {
                      InteractionWarningKind.duplicate =>
                        l10n.warnTitleDuplicate,
                      InteractionWarningKind.allergy => l10n.warnTitleAllergy,
                      InteractionWarningKind.interaction =>
                        l10n.warnTitleInteraction,
                    },
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.reportPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Keeps the title in the middle (the close button's width).
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, AppLocalizations l10n) {
    final severe = data.severity == InteractionSeverity.severe;
    final badgeColor = severe
        ? AppColors.interactionWarningRed
        : AppColors.interactionWarningAmber;
    final explanation = switch (data.kind) {
      InteractionWarningKind.duplicate => l10n.warnExplainDuplicate(
        data.drugName,
      ),
      InteractionWarningKind.allergy => l10n.warnExplainAllergy(
        data.drugName,
        data.others.join(', '),
      ),
      InteractionWarningKind.interaction => l10n.warnExplainInteraction(
        data.drugName,
        data.others.join(', '),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.interactionWarningCardShadow,
            blurRadius: 40,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeroIcon(badgeColor),
          const SizedBox(height: 16),
          if (_hasBadge) ...[
            Container(
              key: const Key('warn-severity'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                severe ? l10n.warnSeveritySevere : l10n.warnSeverityModerate,
                style: const TextStyle(
                  color: AppColors.surface,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            switch (data.kind) {
              InteractionWarningKind.duplicate => l10n.warnCardDuplicate,
              InteractionWarningKind.allergy => l10n.warnCardAllergy,
              InteractionWarningKind.interaction => l10n.warnCardInteraction,
            },
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          _buildChips(),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              explanation,
              key: const Key('warn-explanation'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.permissionsHeader,
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildDisclaimer(l10n),
          const SizedBox(height: 20),
          _buildActions(context, l10n),
        ],
      ),
    );
  }

  Widget _buildHeroIcon(Color color) {
    return Container(
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.shareTileFill,
        border: Border.all(color: color, width: 3),
      ),
      child: Icon(
        _isDuplicate ? Icons.content_copy_rounded : Icons.warning_amber_rounded,
        color: color,
        size: 38,
      ),
    );
  }

  /// The medicines involved: the one being added, and the ones it clashes with.
  Widget _buildChips() {
    final names = [data.drugName, ...data.others];

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < names.length; i++) ...[
          if (i > 0)
            const Text(
              '×',
              style: TextStyle(
                color: AppColors.shareSecondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          _chip(names[i]),
        ],
      ],
    );
  }

  Widget _chip(String name) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
        decoration: BoxDecoration(
          color: AppColors.shareTileFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.shareBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.medication_rounded,
              color: AppColors.shareSecondaryText,
              size: 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.shareSecondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimer(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.shareTileFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.shareBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_rounded,
            color: AppColors.interactionWarningAmber,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isAllergy ? l10n.warnDisclaimerAllergy : l10n.warnDisclaimer,
              key: const Key('warn-disclaimer'),
              style: const TextStyle(
                color: AppColors.shareSecondaryText,
                fontSize: 12,
                height: 1.42,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            key: const Key('warn-proceed'),
            onPressed: () => _close(context, InteractionWarningAction.proceed),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.interactionWarningRed,
              foregroundColor: AppColors.surface,
              elevation: 4,
              shadowColor: AppColors.interactionWarningRedShadow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _isDuplicate || _isAllergy
                  ? l10n.warnProceedDuplicate
                  : l10n.warnProceed,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            key: const Key('warn-back'),
            onPressed: () => _close(context, InteractionWarningAction.goBack),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.shareTileFill,
              foregroundColor: AppColors.interactionWarningGreen,
              side: const BorderSide(
                color: AppColors.interactionWarningGreen,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n.warnGoBack,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
