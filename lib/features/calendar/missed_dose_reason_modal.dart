import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dose.dart';
import '../../widgets/medicine_photo.dart';
import 'calendar_data.dart';

/// The words of a missed-dose reason, in the person's language.
class MissedReasonLabels {
  const MissedReasonLabels._();

  static String of(AppLocalizations l10n, MissedDoseReason reason) {
    return switch (reason) {
      MissedDoseReason.forgot => l10n.missedReasonForgot,
      MissedDoseReason.sideEffect => l10n.missedReasonSideEffect,
      MissedDoseReason.ranOut => l10n.missedReasonRanOut,
      MissedDoseReason.other => l10n.missedReasonOther,
    };
  }
}

/// What the person chose in the missed-dose dialog. A null result means the
/// dialog was closed, dismissed or "Skip for now": nothing is saved.
class MissedDoseReasonResult {
  const MissedDoseReasonResult({
    required this.reason,
    this.otherText,
    this.note,
  });

  /// The reason code that is stored (never a piece of text).
  final MissedDoseReason reason;

  /// What the person typed for "Other" (null for the other reasons).
  final String? otherText;

  /// Optional extra details.
  final String? note;

  /// The text stored next to the code: the typed reason and the note, joined.
  /// Null when there is none (a plain "Forgot" stores only its code).
  String? get storedText {
    final parts = <String>[
      if (otherText != null && otherText!.isNotEmpty) otherText!,
      if (note != null && note!.isNotEmpty) note!,
    ];
    return parts.isEmpty ? null : parts.join(' — ');
  }

  /// What to say back to the person: the typed reason for "Other", else the
  /// name of the reason.
  String describe(AppLocalizations l10n) {
    if (reason == MissedDoseReason.other &&
        otherText != null &&
        otherText!.isNotEmpty) {
      return otherText!;
    }
    return MissedReasonLabels.of(l10n, reason);
  }
}

/// The limits (the rules allow 500 characters in all).
const int missedReasonMaxOther = 100;
const int missedReasonMaxNote = 300;

/// Asks why [dose] was missed. [initialReason] pre-selects the reason that is
/// already saved, when it is being changed.
Future<MissedDoseReasonResult?> showMissedDoseReasonModal(
  BuildContext context, {
  required DoseHistoryItem dose,
  DateTime? doseDate,
  MissedDoseReason? initialReason,
}) {
  return showGeneralDialog<MissedDoseReasonResult>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).missedReasonBarrier,
    barrierColor: AppColors.headerDark.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460, maxHeight: 650),
              child: _MissedDoseReasonCard(
                dose: dose,
                doseDate: doseDate ?? DateTime.now(),
                initialReason: initialReason,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _MissedDoseReasonCard extends StatefulWidget {
  const _MissedDoseReasonCard({
    required this.dose,
    required this.doseDate,
    this.initialReason,
  });

  final DoseHistoryItem dose;
  final DateTime doseDate;
  final MissedDoseReason? initialReason;

  @override
  State<_MissedDoseReasonCard> createState() => _MissedDoseReasonCardState();
}

enum _Problem { pick, typeIt }

class _MissedDoseReasonCardState extends State<_MissedDoseReasonCard> {
  final TextEditingController _otherController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late MissedDoseReason? _selected = widget.initialReason;
  _Problem? _problem;

  bool get _isOther => _selected == MissedDoseReason.other;

  @override
  void dispose() {
    _otherController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _select(MissedDoseReason reason) {
    setState(() {
      _selected = reason;
      _problem = null;
      if (reason != MissedDoseReason.other) _otherController.clear();
    });
  }

  void _save() {
    final selected = _selected;
    if (selected == null) {
      setState(() => _problem = _Problem.pick);
      return;
    }

    String? otherText;
    if (selected == MissedDoseReason.other) {
      otherText = _otherController.text.trim();
      if (otherText.isEmpty) {
        setState(() => _problem = _Problem.typeIt);
        return;
      }
    }

    final note = _notesController.text.trim();
    Navigator.of(context).pop(
      MissedDoseReasonResult(
        reason: selected,
        otherText: otherText,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  void _skip() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      color: AppColors.transparent,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.only(bottom: keyboardHeight > 0 ? 6 : 0),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(l10n),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.missedReasonBorder),
                  const SizedBox(height: 14),
                  _reasons(l10n),
                  const SizedBox(height: 13),
                  _notes(l10n),
                  if (_problem != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      key: const Key('missed-reason-problem'),
                      _problem == _Problem.pick
                          ? l10n.missedReasonPick
                          : l10n.missedReasonTypeIt,
                      style: const TextStyle(
                        color: AppColors.missedReasonDanger,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _saveButton(l10n),
                  const SizedBox(height: 7),
                  _skipButton(l10n),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ header

  Widget _header(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final meta =
        '${widget.dose.time} · ${DateFormat.yMMMd(locale).format(widget.doseDate)}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicineAvatar(type: widget.dose.medicineType, size: 46),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.missedReasonTitle,
                style: const TextStyle(
                  color: AppColors.missedReasonDanger,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.dose.medicineName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Tooltip(
          message: l10n.missedReasonClose,
          child: InkResponse(
            key: const Key('missed-reason-close'),
            onTap: () => Navigator.of(context).pop(),
            radius: 24,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.missedReasonCloseBackground,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.formSubtitle,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ reasons

  Widget _reasons(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.missedReasonQuestion,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          l10n.missedReasonHelp,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 11),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _chip(MissedDoseReason.forgot, Icons.check_rounded, l10n),
            _chip(
              MissedDoseReason.sideEffect,
              Icons.health_and_safety_outlined,
              l10n,
            ),
            _chip(MissedDoseReason.ranOut, Icons.inventory_2_outlined, l10n),
            _chip(MissedDoseReason.other, Icons.more_horiz_rounded, l10n),
          ],
        ),
        if (_isOther) ...[
          const SizedBox(height: 9),
          TextField(
            key: const Key('missed-reason-other'),
            controller: _otherController,
            maxLength: missedReasonMaxOther,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_problem != null) setState(() => _problem = null);
            },
            decoration: _fieldDecoration(l10n.missedReasonOtherHint),
          ),
        ],
      ],
    );
  }

  Widget _chip(MissedDoseReason reason, IconData icon, AppLocalizations l10n) {
    final selected = _selected == reason;

    return InkWell(
      key: Key('missed-reason-${reason.name}'),
      onTap: () => _select(reason),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.missedReasonSelectedBackground
              : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? AppColors.missedReasonSelected
                : AppColors.missedReasonBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? AppColors.missedReasonSelected
                  : AppColors.formSubtitle,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                MissedReasonLabels.of(l10n, reason),
                style: TextStyle(
                  color: selected
                      ? AppColors.missedReasonSelected
                      : AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ notes

  Widget _notes(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.missedReasonNotesLabel,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const Key('missed-reason-note'),
          controller: _notesController,
          minLines: 2,
          maxLines: 3,
          maxLength: missedReasonMaxNote,
          textCapitalization: TextCapitalization.sentences,
          decoration: _fieldDecoration(l10n.missedReasonNotesHint),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.fieldHint, fontSize: 12),
      filled: true,
      fillColor: AppColors.missedReasonFieldBackground,
      contentPadding: const EdgeInsets.all(11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: AppColors.missedReasonBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: AppColors.formAccent),
      ),
    );
  }

  // ------------------------------------------------------------ buttons

  Widget _saveButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        key: const Key('missed-reason-save'),
        onPressed: _save,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.missedReasonSelected,
          foregroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Text(
          l10n.missedReasonSave,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _skipButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        key: const Key('missed-reason-skip'),
        onPressed: _skip,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.missedReasonSelected,
          side: const BorderSide(color: AppColors.missedReasonSelected),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Text(
          l10n.missedReasonSkip,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
