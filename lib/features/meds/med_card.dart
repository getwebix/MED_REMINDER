import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/dose_time.dart';
import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/medicine_photo.dart';
import 'med_card_info.dart';
import '../../core/pill_color.dart';

// ============================================================
// MEDICINE PRESENTATION
//
// Turns a Firestore [Medication] into what one card shows.
// ============================================================

class MedCardData {
  const MedCardData({
    required this.id,
    required this.name,
    required this.dose,
    required this.type,
    required this.frequency,
    required this.info,
    required this.asOf,
    required this.isArchived,
    this.color,
  });

  /// The pill colour picked on Add Medication (a small dot on the photo).
  final PillColor? color;

  final String id;
  final String name;
  final String dose;
  final MedicineType type;
  final String frequency;

  /// Next dose, supply and course of this medicine (each may be unknown).
  final MedCardInfo info;

  /// The time [info] was worked out for.
  final DateTime asOf;
  final bool isArchived;

  bool get isLowStock => info.isLowStock;

  bool get isCourse => info.isCourse;

  /// The bar under the card: how far through a course, else how much of the
  /// package is left; null when neither is known.
  double? get barValue =>
      info.isCourse ? info.courseProgress : info.supplyProgress;

  bool get hasBar => info.isCourse || info.hasSupplyInfo;
}

// ============================================================
// DATE FORMATS
//
// Building a DateFormat parses its pattern, so each (kind, language) is built
// once and kept, not once per card per rebuild.
// ============================================================

enum _FormatKind { date, weekday }

final Map<String, DateFormat> _formats = {};

DateFormat _dateFormat(_FormatKind kind, String locale) {
  return _formats.putIfAbsent(
    '${kind.name}|$locale',
    () => kind == _FormatKind.date
        ? DateFormat.yMMMd(locale)
        : DateFormat.E(locale),
  );
}

// ============================================================
// SWIPE MEDICINE CARD
//
// Swipe towards the end of the line to show "Discontinue". The finger moves
// the card directly through an [AnimationController]; nothing is rebuilt while
// dragging except the sideways shift, and the card itself (its text, photo
// and bar) is built once and only repainted.
// ============================================================

class SwipeMedicineCard extends StatefulWidget {
  const SwipeMedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
    required this.onDiscontinue,
  });

  final MedCardData medicine;
  final VoidCallback onTap;
  final VoidCallback onDiscontinue;

  @override
  State<SwipeMedicineCard> createState() => _SwipeMedicineCardState();
}

class _SwipeMedicineCardState extends State<SwipeMedicineCard>
    with SingleTickerProviderStateMixin {
  static const double _actionWidth = 100;

  /// How far the card is slid open: 0 closed .. 1 open. Which way that is on
  /// screen depends on the reading direction: left in LTR, right in Arabic
  /// (Discontinue sits at the end of the card).
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );

  bool get _rtl => Directionality.of(context) == ui.TextDirection.rtl;

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final opening = _rtl ? details.delta.dx : -details.delta.dx;
    _open.value = (_open.value + opening / _actionWidth).clamp(0.0, 1.0);
  }

  void _handleDragEnd(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    final opening = _rtl ? v : -v;
    final open = opening > 300 || _open.value > 0.5;
    _open.animateTo(open ? 1 : 0, curve: Curves.easeOut);
  }

  void _close() {
    if (_open.value == 0) return;
    _open.animateTo(0, curve: Curves.easeOut);
  }

  void _handleDiscontinueTap() {
    _close();
    widget.onDiscontinue();
  }

  void _handleTap() {
    if (_open.value != 0) {
      _close();
      return;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sign = _rtl ? 1.0 : -1.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: _actionWidth,
                child: Material(
                  color: AppColors.error,
                  child: InkWell(
                    onTap: _handleDiscontinueTap,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.archive_outlined,
                          color: AppColors.surface,
                          size: 23,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l10n.medsDiscontinue,
                          style: const TextStyle(
                            color: AppColors.surface,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            customSemanticsActions: {
              CustomSemanticsAction(label: l10n.medsDiscontinue):
                  _handleDiscontinueTap,
            },
            // The gesture area moves WITH the card, so it never covers the
            // Discontinue button that the card uncovers.
            //
            // The card is passed as [child]: it is not rebuilt for every
            // frame of the drag, only moved.
            child: AnimatedBuilder(
              animation: _open,
              child: RepaintBoundary(
                child: MedicineCardContent(medicine: widget.medicine),
              ),
              builder: (context, child) => Transform.translate(
                offset: Offset(sign * _open.value * _actionWidth, 0),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: _handleDragUpdate,
                  onHorizontalDragEnd: _handleDragEnd,
                  onTap: _handleTap,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEDICINE CARD (archived — no swipe)
// ============================================================

class MedicineCard extends StatelessWidget {
  const MedicineCard({super.key, required this.medicine, required this.onTap});

  final MedCardData medicine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MedicineCardContent(medicine: medicine),
    );
  }
}

// ============================================================
// MEDICINE CARD CONTENT
// ============================================================

class MedicineCardContent extends StatelessWidget {
  const MedicineCardContent({super.key, required this.medicine});

  final MedCardData medicine;

  /// "Next: 8:30 AM", "Next: Tomorrow, 8:30 AM", "Next: Mon, 8:30 AM"; null
  /// when there is no next dose.
  static String? _nextDoseText(
    BuildContext context,
    MedCardInfo info,
    DateTime asOf,
  ) {
    final at = info.nextDoseAt;
    final offset = info.localDayOffset(asOf);
    if (at == null || offset == null) return null;

    final l10n = AppLocalizations.of(context);
    final time = formatDoseTime(context, at);

    if (offset <= 0) return l10n.medsNext(time);
    if (offset == 1) return l10n.medsNextTomorrow(time);

    final day = _dateFormat(
      _FormatKind.weekday,
      Localizations.localeOf(context).toString(),
    ).format(at.toLocal());
    return l10n.medsNextOn(day, time);
  }

  /// Under the bar: "Day 4 of 10" for a course, else the days of supply left
  /// (or the count when only the count is known).
  static String _barLabel(AppLocalizations l10n, MedCardInfo info) {
    if (info.isCourse) {
      return l10n.medsDayOf(info.courseDay!, info.courseTotalDays!);
    }
    final days = info.daysLeft;
    if (days != null) return l10n.medsDaysLeft(days);
    return info.stock!.supplyLabelFor(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final isLow = medicine.isLowStock;
    final isCourse = medicine.isCourse;
    final l10n = AppLocalizations.of(context);
    final info = medicine.info;
    final nextText = _nextDoseText(context, info, medicine.asOf);
    final endsText = isCourse && info.courseEndDate != null
        ? l10n.medsEnds(
            _dateFormat(
              _FormatKind.date,
              Localizations.localeOf(context).toString(),
            ).format(info.courseEndDate!),
          )
        : null;
    final line = isCourse ? endsText : nextText;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              MedicinePhoto(type: medicine.type, highlight: isLow),
              if (medicine.color != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    key: Key('med-card-color-${medicine.id}'),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: medicine.color!.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 2),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        medicine.dose.isEmpty
                            ? medicine.name
                            : '${medicine.name} ${medicine.dose}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isLow)
                      _MedicineBadge(
                        text: l10n.medsLowStock,
                        background: AppColors.lowBadgeBackground,
                        foreground: AppColors.lowBadgeText,
                      )
                    else if (isCourse)
                      _MedicineBadge(
                        text: l10n.medsBadgeActive,
                        background: AppColors.successBackground,
                        foreground: AppColors.success,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${medicineTypeLabel(l10n, medicine.type)} · ${medicine.frequency}',
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 10,
                  ),
                ),
                // Only what is known: no "Next: —" for a medicine that has no
                // next dose (as-needed, finished, archived).
                if (line != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        isCourse
                            ? Icons.error_outline_rounded
                            : Icons.access_time_rounded,
                        size: 12,
                        color: isCourse
                            ? AppColors.lowBadgeText
                            : AppColors.formSubtitle,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isCourse
                                ? AppColors.lowBadgeText
                                : AppColors.formSubtitle,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (medicine.hasBar) ...[
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: medicine.barValue,
                                minHeight: 6,
                                backgroundColor: AppColors.progressTrackLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isLow
                                      ? AppColors.lowBadgeText
                                      : AppColors.formAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _barLabel(l10n, info),
                              style: TextStyle(
                                color: isLow
                                    ? AppColors.lowBadgeText
                                    : AppColors.formSubtitle,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.formSubtitle,
                        size: 19,
                      ),
                    ],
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

// ============================================================
// MEDICINE BADGE
// ============================================================

class _MedicineBadge extends StatelessWidget {
  const _MedicineBadge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
