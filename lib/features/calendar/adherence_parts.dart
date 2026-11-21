import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../core/reports/report_models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/medicine_photo.dart';
import 'adherence_data.dart';
import 'adherence_figures.dart';

/// The colour of a percentage: green from 85, amber from 70, red below.
Color adherenceColor(int percent) {
  if (percent >= 85) return AppColors.calendarTaken;
  if (percent >= 70) return AppColors.adherenceSkipped;
  return AppColors.calendarMissed;
}

/// The ring with the percentage and the goal.
class AdherenceGoalRing extends StatelessWidget {
  const AdherenceGoalRing({super.key, required this.total});

  final AdherenceCounts total;

  @override
  Widget build(BuildContext context) {
    const goal = AdherenceData.goalPercent;

    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: CircularProgressIndicator(
              value: total.progress,
              strokeWidth: 7,
              backgroundColor: AppColors.progressTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.formAccent,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${total.percent}%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context).adherenceGoal(goal),
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A box with a number and its word (Taken, Missed, Skipped).
class AdherenceSummaryBox extends StatelessWidget {
  const AdherenceSummaryBox({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.surface, size: 18),
          ),
          const SizedBox(height: 7),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 17,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.formSubtitle, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// One medicine: its picture, name, percentage, bar and counts.
class AdherenceMedicationRow extends StatelessWidget {
  const AdherenceMedicationRow({
    super.key,
    required this.med,
    required this.type,
  });

  final MedicationFigures med;

  /// The kind of medicine, or null while it is not known.
  final MedicineType? type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = med.counts;
    final color = adherenceColor(counts.percent);
    final breakdown = [
      l10n.adherenceTakenCount(counts.taken),
      if (counts.missed > 0) l10n.adherenceMissedCount(counts.missed),
      if (counts.skipped > 0) l10n.adherenceSkippedCount(counts.skipped),
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicineAvatar(type: type, size: 44),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      med.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${counts.percent}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: counts.progress,
                  minHeight: 6,
                  backgroundColor: AppColors.progressTrackLight,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      breakdown,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (med.doseLabel.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text(
                      med.doseLabel,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
