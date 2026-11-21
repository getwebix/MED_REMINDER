import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/reports/report_models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';

/// The white rounded card with a soft shadow used all over the Reports screen.
const reportCardDecoration = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.all(Radius.circular(12)),
  boxShadow: [
    BoxShadow(
      color: AppColors.reportConfigShadow,
      blurRadius: 20,
      offset: Offset(0, 4),
      spreadRadius: -2,
    ),
  ],
);

/// A small heading above a block of the form.
class ReportLabel extends StatelessWidget {
  const ReportLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.66,
          color: AppColors.permissionsSecondary,
        ),
      ),
    );
  }
}

/// A short grey (or red) explanation under a block of the form.
class ReportNote extends StatelessWidget {
  const ReportNote(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          height: 1.3,
          color: color ?? AppColors.permissionsSecondary,
        ),
      ),
    );
  }
}

/// The profile the report is made for (only its name: the profile is chosen on
/// Home).
class ReportProfileCard extends StatelessWidget {
  const ReportProfileCard({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: reportCardDecoration,
      child: Row(
        children: [
          AppAvatar(
            size: 36,
            ringColor: AppColors.reportChipHigh.withValues(alpha: 0.4),
            ringWidth: 1,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name.isEmpty ? '—' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.reportPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The "N days" pill next to the range heading.
class ReportDaysBadge extends StatelessWidget {
  const ReportDaysBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.permissionsBadgeBackground.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.permissionsGreen,
        ),
      ),
    );
  }
}

/// One of the range choices (7 days, 30 days, ...).
class ReportRangeChip extends StatelessWidget {
  const ReportRangeChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.locked = false,
  });

  final String label;
  final bool active;

  /// Null while the screen is busy.
  final VoidCallback? onTap;

  /// Shows a lock (the choice needs Pro).
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.surface : AppColors.permissionsSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.reportConfigShadow,
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (locked) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.lock_outline_rounded,
                key: const Key('report-pro-lock'),
                size: 14,
                color: color,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The From / To box.
class ReportDateCard extends StatelessWidget {
  const ReportDateCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: reportCardDecoration,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: AppColors.permissionsSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.reportPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(icon, size: 18, color: AppColors.permissionsSecondary),
          ],
        ),
      ),
    );
  }
}

/// One line of "what to include": picture, name, description, tick.
class ReportOptionRow extends StatelessWidget {
  const ReportOptionRow({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.reportPrimary,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.25,
                        color: AppColors.permissionsSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.permissionsGreen
                      : AppColors.permissionsInactiveFill,
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: selected ? AppColors.surface : AppColors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Your report will contain: 7 days · Adherence · ...".
class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({
    super.key,
    required this.line,
    required this.showLargeNote,
  });

  /// The days and the chosen sections, already joined.
  final String line;
  final bool showLargeNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.permissionsChipFill,
            AppColors.permissionsInactiveFill.withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.permissionsHeader,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              size: 18,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.rptSummaryTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.reportPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  line,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: AppColors.permissionsSecondary,
                  ),
                ),
                if (showLargeNote) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.rptLargeNote,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: AppColors.permissionsSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "No data" / "Too many records" / "Something went wrong" under the form.
class ReportMessageCard extends StatelessWidget {
  const ReportMessageCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String body;

  /// When set a Try again button is shown.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: reportCardDecoration,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: AppColors.permissionsSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.reportPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: AppColors.permissionsSecondary,
                    ),
                  ),
                  if (onRetry != null)
                    TextButton(
                      onPressed: onRetry,
                      child: Text(AppLocalizations.of(context).rptTryAgain),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card shown when the report is made: period, the figures and the files.
class ReportReadyCard extends StatelessWidget {
  const ReportReadyCard({
    super.key,
    required this.period,
    required this.counts,
    required this.notes,
    required this.fileInfo,
  });

  /// "1 Nov – 7 Nov · 7 days".
  final String period;

  /// The totals, or null when the report has no adherence section.
  final AdherenceCounts? counts;

  /// What is not in the report (a section left out or cut short).
  final List<String> notes;

  final String fileInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = counts;

    Widget stat(String label, int n, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            '$n',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.permissionsSecondary,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: reportCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AppColors.permissionsGreen,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.rptReadyTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.reportPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            period,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.permissionsSecondary,
            ),
          ),
          if (c != null && c.hasData) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  c.decided == 0 ? '–' : '${c.percent}%',
                  key: const Key('report-percent'),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.permissionsGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${l10n.rptLOverallAdherence}\n'
                      '${c.decided} ${l10n.rptLDecidedDoses}',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: AppColors.permissionsSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                stat(l10n.rptLTaken, c.taken, AppColors.permissionsGreen),
                stat(l10n.rptLMissed, c.missed, AppColors.error),
                stat(l10n.rptLSkipped, c.skipped, AppColors.adherenceSkipped),
                stat(
                  l10n.rptLPending,
                  c.pending,
                  AppColors.permissionsSecondary,
                ),
              ],
            ),
          ],
          for (final n in notes) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.permissionsSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    n,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: AppColors.permissionsSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text(
            fileInfo,
            key: const Key('report-file-info'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.reportPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A big button of the finished report (Preview, Share PDF, Share CSV).
class ReportActionButton extends StatelessWidget {
  const ReportActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    if (filled) {
      return ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.permissionsGreen,
          foregroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(52),
          shape: shape,
        ),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.permissionsGreen,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.permissionsGreen),
        shape: shape,
      ),
      child: child,
    );
  }
}

/// The Generate button with its helper lines (nothing chosen, no profile, the
/// privacy note).
class ReportGenerateButton extends StatelessWidget {
  const ReportGenerateButton({
    super.key,
    required this.busy,
    required this.loading,
    required this.enabled,
    required this.noSection,
    required this.noProfile,
    required this.onGenerate,
  });

  /// A report is being made (reading the data or building the files).
  final bool busy;

  /// The data is being read (otherwise the files are being built).
  final bool loading;
  final bool enabled;
  final bool noSection;
  final bool noProfile;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final Widget child = busy
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(loading ? l10n.rptLoadingData : l10n.rptBuilding),
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.description, size: 22),
              const SizedBox(width: 10),
              Flexible(child: Text(l10n.rptGenerate)),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: enabled ? onGenerate : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.permissionsGreen,
              foregroundColor: AppColors.surface,
              disabledBackgroundColor: busy
                  ? AppColors.permissionsGreen
                  : AppColors.permissionsChipFill,
              disabledForegroundColor: busy
                  ? AppColors.surface
                  : AppColors.permissionsSecondary,
              elevation: 4,
              shadowColor: AppColors.reportGenerateShadow,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: child,
          ),
        ),
        if (noSection) ...[
          const SizedBox(height: 6),
          Text(
            l10n.rptSelectOne,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.permissionsErrorText,
            ),
          ),
        ],
        if (noProfile) ...[
          const SizedBox(height: 6),
          Text(
            l10n.vitalsErrNoProfile,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.permissionsErrorText,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock,
              size: 14,
              color: AppColors.permissionsSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n.rptPrivacyNote,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                  color: AppColors.permissionsSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
