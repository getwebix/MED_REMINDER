import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/dose_time.dart';
import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dose.dart' as dose_model;
import '../../widgets/medicine_photo.dart';
import '../meds/missed_dose_reason_sheet.dart';

// ============================================================
// DOSE CARD
// ============================================================

class HomeDoseCard extends StatelessWidget {
  const HomeDoseCard({
    super.key,
    required this.dose,
    required this.type,
    required this.onTaken,
    required this.onSkip,
    required this.onSnooze,
    required this.onCardTap,
    this.canAct = true,
  });

  /// False for a viewer: the Taken / Skip / Snooze buttons are not shown.
  final bool canAct;

  final dose_model.Dose dose;

  /// The kind of medicine (null while unknown: a plain icon is shown).
  final MedicineType? type;
  final VoidCallback onTaken;
  final void Function(String? reason) onSkip;
  final VoidCallback onSnooze;
  final VoidCallback onCardTap;

  String _timeLabel(BuildContext context) =>
      formatDoseTime(context, dose.scheduledAt);

  Future<void> _confirmSkipWithReason(BuildContext context) async {
    final choice = await MissedDoseReasonSheet.show(
      context,
      medName: dose.medName,
      scheduledTimeLabel: _timeLabel(context),
    );
    // Sheet closed without choosing: the dose is NOT skipped.
    if (choice == null) return;
    onSkip(choice.reason);
  }

  String get _detailsLabel {
    if (dose.doseLabel != null && dose.doseLabel!.isNotEmpty) {
      return dose.doseLabel!;
    }
    return dose.medName;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final isTaken = dose.status == dose_model.DoseStatus.taken;
    final isSkipped = dose.status == dose_model.DoseStatus.skipped;
    final isPending =
        dose.status == dose_model.DoseStatus.pending ||
        dose.status == dose_model.DoseStatus.snoozed;

    return GestureDetector(
      onTap: (isPending || isTaken) ? onCardTap : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: isPending
              ? Border.all(color: AppColors.formAccent, width: 1.2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isPending
                  ? AppColors.formAccent.withValues(alpha: 0.30)
                  : AppColors.textPrimary.withValues(alpha: 0.035),
              offset: const Offset(0, 4),
              blurRadius: isPending ? 0 : 6,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (type != null)
                  MedicinePhoto(type: type!, size: 46)
                else
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cardFill,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textPrimary.withValues(alpha: 0.08),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      isTaken ? Icons.check_rounded : Icons.medication_outlined,
                      size: 24,
                      color: isTaken
                          ? AppColors.success
                          : isPending
                          ? AppColors.formAccent
                          : AppColors.fieldHint,
                    ),
                  ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dose.medName,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: isTaken
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _detailsLabel,
                        style: const TextStyle(
                          color: AppColors.formSubtitle,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            isTaken ? Icons.check_circle : Icons.access_time,
                            size: 14,
                            color: isTaken
                                ? AppColors.success
                                : AppColors.formSubtitle,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _timeLabel(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isTaken
                                    ? AppColors.success
                                    : AppColors.formSubtitle,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: dose.status),
              ],
            ),
            if (isPending && canAct) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      '✓ ${l10n.homeActionTaken}',
                      filled: true,
                      onTap: onTaken,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _actionButton(
                      l10n.homeActionSkip,
                      onTap: () => _confirmSkipWithReason(context),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _actionButton(
                      l10n.homeActionSnooze,
                      onTap: onSnooze,
                    ),
                  ),
                ],
              ),
            ],
            if (isSkipped) ...[
              const SizedBox(height: 8),
              Text(
                l10n.homeSkippedNote,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    String label, {
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return _DoseActionButton(label: label, onTap: onTap, filled: filled);
  }
}

/// One of the Taken / Skip / Snooze buttons: a real button for screen readers,
/// with a ripple and a touch target of at least 48 px.
class _DoseActionButton extends StatelessWidget {
  const _DoseActionButton({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: filled ? AppColors.formAccent : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.formAccent),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: filled ? AppColors.surface : AppColors.formAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// STATUS BADGE
// ============================================================

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final dose_model.DoseStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    switch (status) {
      case dose_model.DoseStatus.pending:
        return _badge(
          background: AppColors.pendingBackground,
          foreground: AppColors.statusPendingText,
          text: l10n.homeStatusPending,
        );
      case dose_model.DoseStatus.taken:
        return _badge(
          background: AppColors.successBackground,
          foreground: AppColors.success,
          text: '✓ ${l10n.homeStatusTaken}',
        );
      case dose_model.DoseStatus.snoozed:
        return _badge(
          background: AppColors.pendingBackground,
          foreground: AppColors.formAccent,
          text: l10n.homeStatusPending,
        );
      case dose_model.DoseStatus.missed:
        return _badge(
          background: AppColors.hintBackground,
          foreground: AppColors.error,
          text: l10n.homeStatusMissed,
        );
      case dose_model.DoseStatus.skipped:
        return _badge(
          background: AppColors.hintBackground,
          foreground: AppColors.hintAccent,
          text: l10n.homeStatusSkipped,
        );
    }
  }

  Widget _badge({
    required Color background,
    required Color foreground,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
