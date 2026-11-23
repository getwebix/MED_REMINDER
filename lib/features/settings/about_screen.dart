import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_info_service.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/legal_doc_sheet.dart';
import 'about_data.dart';

/// Settings → About: the app's name and installed version, the Terms of
/// Service, Privacy Policy and open source licenses, and the credits.
///
/// There is no "up to date" line: the app does not check for updates, so it
/// cannot say so.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.showLegal});

  /// For tests: opens a document ('terms', 'privacy' or 'licenses') (null =
  /// the real one).
  @visibleForTesting
  final void Function(BuildContext context, String id)? showLegal;

  void _openLegal(BuildContext context, String id) {
    (showLegal ?? (c, i) => LegalDocSheet.show(c, i))(context, id);
  }

  void _onBottomNavigationTap(BuildContext context, int index) {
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
          _buildHeader(context, l10n),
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
                        _buildAppInfoCard(l10n),
                        const SizedBox(height: 16),
                        _buildLegalCard(context, l10n),
                        const SizedBox(height: 16),
                        _buildCreditsCard(l10n),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            l10n.aboutFooter,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.permissionsSecondary,
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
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
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 4,
        onTap: (index) => _onBottomNavigationTap(context, index),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Image.asset(
                'assets/images/med_reminder_logo.png',
                height: 28,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.aboutTitle,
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

  Widget _buildAppInfoCard(AppLocalizations l10n) {
    return _card(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.permissionsHeader,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.permissionsHeaderShadow,
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/med_reminder_logo.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.aboutAppName,
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.aboutVersion(
              AppInfoService.instance.version,
              AppInfoService.instance.buildNumber,
            ),
            key: const Key('about-version'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalCard(BuildContext context, AppLocalizations l10n) {
    final ids = AboutData.legalDocIds;

    return _card(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < ids.length; i++) ...[
            if (i > 0)
              Container(
                height: 1,
                color: AppColors.reportSurfaceContainer,
                margin: const EdgeInsetsDirectional.only(start: 56),
              ),
            _legalRow(context, l10n, ids[i]),
          ],
        ],
      ),
    );
  }

  Widget _legalRow(BuildContext context, AppLocalizations l10n, String id) {
    final icon = switch (id) {
      'terms' => Icons.description_outlined,
      'privacy' => Icons.shield_outlined,
      _ => Icons.code_rounded,
    };
    final title = switch (id) {
      'terms' => l10n.aboutTerms,
      'privacy' => l10n.aboutPrivacy,
      _ => l10n.aboutLicenses,
    };

    return InkWell(
      key: Key('about-$id'),
      onTap: () => _openLegal(context, id),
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
                  size: 20,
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
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.permissionsSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreditsCard(AppLocalizations l10n) {
    final ids = AboutData.creditIds;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.aboutCredits.toUpperCase(),
            style: const TextStyle(
              color: AppColors.permissionsHeader,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < ids.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.reportSurfaceContainer,
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    switch (ids[i]) {
                      'design' => l10n.aboutCreditsDesign,
                      'drugData' => l10n.aboutCreditsDrugData,
                      _ => l10n.aboutCreditsIcons,
                    },
                    style: const TextStyle(
                      color: AppColors.permissionsSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    switch (ids[i]) {
                      'design' => l10n.aboutCreditsDesignValue,
                      'drugData' => l10n.aboutCreditsDrugDataValue,
                      _ => l10n.aboutCreditsIconsValue,
                    },
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.permissionsHeader,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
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
