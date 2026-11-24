import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/medication.dart';
import '../../models/schedule.dart';
import 'schedule_label.dart';

/// The text fields of the Add and Edit Medication screens and what is read
/// from them.
class MedicationFormControllers {
  final name = TextEditingController();
  final strength = TextEditingController();
  final form = TextEditingController();
  final doseAmount = TextEditingController();
  final doseUnit = TextEditingController();
  final instructions = TextEditingController();

  void dispose() {
    name.dispose();
    strength.dispose();
    form.dispose();
    doseAmount.dispose();
    doseUnit.dispose();
    instructions.dispose();
  }

  /// The text of a field, or null when it is empty.
  static String? textOrNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  /// The dose amount typed (a point or a comma may be the decimal mark).
  /// Null when the field is empty.
  double? get doseAmountValue {
    final text = doseAmount.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  /// A dose amount was typed but is not a number above zero.
  bool get doseAmountInvalid {
    if (doseAmount.text.trim().isEmpty) return false;
    final value = doseAmountValue;
    return value == null || value <= 0;
  }

  /// Fills the dose amount of a stored medicine ("1", "0.5").
  void setDoseAmount(double? value) {
    if (value == null) {
      doseAmount.clear();
    } else {
      doseAmount.text = value == value.truncateToDouble()
          ? value.toInt().toString()
          : value.toString();
    }
  }
}

class MedicationFormHeading extends StatelessWidget {
  const MedicationFormHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// A labelled text field in the style of these screens.
class MedicationTextField extends StatelessWidget {
  const MedicationTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Key? fieldKey;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: fieldKey,
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.fieldHint),
            filled: true,
            fillColor: AppColors.surface,
            border: _border(AppColors.outline),
            enabledBorder: _border(AppColors.outline),
            focusedBorder: _border(AppColors.formAccent, 1.5),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

/// Name, strength and form. [onSearch] and [onScan] add the two icons that
/// fill the fields from the catalog or a label (Add only).
class MedicationDrugSection extends StatelessWidget {
  const MedicationDrugSection({
    super.key,
    required this.controllers,
    this.onSearch,
    this.onScan,
  });

  final MedicationFormControllers controllers;
  final VoidCallback? onSearch;
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: MedicationFormHeading(l10n.medFormDrug)),
            if (onSearch != null)
              IconButton(
                key: const Key('med-form-search'),
                onPressed: onSearch,
                icon: const Icon(Icons.search, size: 22),
                color: AppColors.formAccent,
                tooltip: l10n.medFormSearchTooltip,
              ),
            if (onScan != null)
              IconButton(
                key: const Key('med-form-scan'),
                onPressed: onScan,
                icon: const Icon(Icons.document_scanner, size: 22),
                color: AppColors.formAccent,
                tooltip: l10n.addMedScanLabel,
              ),
          ],
        ),
        const SizedBox(height: 8),
        MedicationTextField(
          fieldKey: const Key('med-form-name'),
          controller: controllers.name,
          label: l10n.medFormDrugName,
          hint: l10n.schedExample('Metformin 500 MG'),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: MedicationTextField(
                controller: controllers.strength,
                label: l10n.medFormStrength,
                hint: l10n.schedExample('500 MG'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MedicationTextField(
                controller: controllers.form,
                label: l10n.medFormForm,
                hint: l10n.schedExample(l10n.medFormExampleForm),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MedicationDoseSection extends StatelessWidget {
  const MedicationDoseSection({super.key, required this.controllers});

  final MedicationFormControllers controllers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicationFormHeading(l10n.medFormDose),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: MedicationTextField(
                fieldKey: const Key('med-form-amount'),
                controller: controllers.doseAmount,
                label: l10n.medFormAmount,
                hint: l10n.schedExample('1'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: MedicationTextField(
                controller: controllers.doseUnit,
                label: l10n.medFormUnit,
                hint: l10n.schedExample(l10n.medFormExampleUnit),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MedicationInstructionsSection extends StatelessWidget {
  const MedicationInstructionsSection({super.key, required this.controllers});

  final MedicationFormControllers controllers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicationFormHeading(l10n.medFormInstructions),
        const SizedBox(height: 8),
        MedicationTextField(
          controller: controllers.instructions,
          label: l10n.medFormDirections,
          hint: l10n.medFormDirectionsHint,
          maxLines: 3,
        ),
      ],
    );
  }
}

/// The schedule row: what is set, or "Tap to set schedule".
class MedicationScheduleSection extends StatelessWidget {
  const MedicationScheduleSection({
    super.key,
    required this.schedule,
    required this.onTap,
  });

  final Schedule? schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final set = schedule;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicationFormHeading(l10n.schedTitle),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          excludeSemantics: true,
          label: set == null
              ? l10n.medFormSetSchedule
              : '${ScheduleWords.typeLabel(l10n, set.type)}. '
                    '${ScheduleWords.summary(context, l10n, set)}',
          onTap: onTap,
          child: InkWell(
            key: const Key('med-form-schedule'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: set != null ? AppColors.formAccent : AppColors.outline,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    set != null ? Icons.event_available : Icons.schedule,
                    color: set != null
                        ? AppColors.formAccent
                        : AppColors.fieldHint,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: set == null
                        ? Text(
                            l10n.medFormSetSchedule,
                            style: const TextStyle(color: AppColors.fieldHint),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ScheduleWords.typeLabel(l10n, set.type),
                                key: const Key('med-form-schedule-type'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ScheduleWords.summary(context, l10n, set),
                                key: const Key('med-form-schedule-summary'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.fieldHint),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small header badge: where the medicine's details came from.
class MedicationSourceBadge extends StatelessWidget {
  const MedicationSourceBadge({super.key, required this.source});

  final MedicationSource source;

  IconData get _icon => switch (source) {
    MedicationSource.search => Icons.search,
    MedicationSource.scan => Icons.document_scanner,
    MedicationSource.manual => Icons.edit,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (source) {
      MedicationSource.search => l10n.medFormSourceSearch,
      MedicationSource.scan => l10n.medFormSourceScan,
      MedicationSource.manual => l10n.addMedManualEntry,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.formAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(_icon, size: 16, color: AppColors.formAccent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              key: const Key('med-form-source'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.formAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
