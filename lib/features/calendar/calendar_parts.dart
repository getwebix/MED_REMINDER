import 'package:flutter/material.dart';

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/medicine_photo.dart';
import 'calendar_data.dart';

/// One coloured dot with its word, under the calendar.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.calendarLegendText,
          ),
        ),
      ],
    );
  }
}

/// A slim bar above the calendar: the month could not be refreshed.
class MonthErrorBar extends StatelessWidget {
  const MonthErrorBar({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.hintBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            key: const Key('calendar-month-error'),
            children: [
              Expanded(
                child: Text(
                  AppErrorText.of(l10n, error),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (AppErrorText.canRetry(error))
                TextButton(
                  key: const Key('calendar-month-retry'),
                  onPressed: onRetry,
                  child: Text(l10n.appErrorRetry),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The colour of a dose status.
Color calendarStatusColor(DoseHistoryStatus status) {
  switch (status) {
    case DoseHistoryStatus.taken:
      return AppColors.calendarTaken;
    case DoseHistoryStatus.missed:
      return AppColors.calendarMissed;
    case DoseHistoryStatus.pending:
      return AppColors.statusPendingText;
    case DoseHistoryStatus.upcoming:
      return AppColors.statusUpcoming;
  }
}

/// The word of a dose status, in capitals.
String calendarStatusText(AppLocalizations l10n, DoseHistoryStatus status) {
  final text = switch (status) {
    DoseHistoryStatus.taken => l10n.calendarStatusTaken,
    DoseHistoryStatus.missed => l10n.calendarStatusMissed,
    DoseHistoryStatus.pending => l10n.calendarStatusPending,
    DoseHistoryStatus.upcoming => l10n.calendarStatusUpcoming,
  };
  return text.toUpperCase();
}

/// One dose of the chosen day. A missed dose can be tapped to give the reason.
class CalendarDoseTile extends StatelessWidget {
  const CalendarDoseTile({super.key, required this.dose, this.onTapMissed});

  final DoseHistoryItem dose;

  /// Called when a MISSED dose is tapped (other doses are not tappable).
  final VoidCallback? onTapMissed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColor = calendarStatusColor(dose.status);
    final missed = dose.status == DoseHistoryStatus.missed;

    return InkWell(
      onTap: missed ? onTapMissed : null,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.calendarDoseBackground,
          borderRadius: BorderRadius.circular(11),
          border: missed
              ? Border.all(
                  color: AppColors.calendarMissed.withValues(alpha: 0.25),
                )
              : null,
        ),
        child: Row(
          children: [
            MedicineAvatar(type: dose.medicineType, size: 38),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dose.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dose.subtitle,
                    style: const TextStyle(
                      color: AppColors.formSubtitle,
                      fontSize: 11,
                    ),
                  ),
                  if (missed) ...[
                    const SizedBox(height: 3),
                    Text(
                      dose.hasReason
                          ? l10n.calendarTapUpdateReason
                          : l10n.calendarTapAddReason,
                      style: const TextStyle(
                        color: AppColors.calendarMissed,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 7),
            Text(
              dose.time,
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                calendarStatusText(l10n, dose.status),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
