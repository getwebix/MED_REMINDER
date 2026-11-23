import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import 'add_vitals_entry_data.dart';
import 'vitals_data.dart';
import 'vitals_words.dart';

TextStyle _heading(BuildContext context) => TextStyle(
  color: AppColors.headerDark,
  fontSize: 13,
  fontWeight: FontWeight.w800,
  letterSpacing: VitalsWords.spacing(context, 0.7),
);

/// The dark top bar: back, title, the profile picture.
class AddVitalsHeader extends StatelessWidget {
  const AddVitalsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 66,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.surface,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).vitalsAddTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const AppAvatar(
                  size: 36,
                  ringColor: AppColors.surface,
                  ringWidth: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The four vital types to choose from.
class VitalTypePicker extends StatelessWidget {
  const VitalTypePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final VitalType selected;
  final ValueChanged<VitalType> onSelected;

  static IconData _icon(VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => Icons.monitor_heart_rounded,
      VitalType.bloodGlucose => Icons.water_drop_outlined,
      VitalType.weight => Icons.monitor_weight_outlined,
      VitalType.heartRate => Icons.favorite_border_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.vitalsAddType.toUpperCase(), style: _heading(context)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in VitalType.values)
              _Chip(
                key: Key('vitals-type-${type.name}'),
                label: VitalsWords.name(l10n, type),
                icon: _icon(type),
                selected: type == selected,
                onTap: () => onSelected(type),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.surface : AppColors.formAccent;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.formAccent : AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.formAccent : AppColors.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The value field(s), the usual range, the last reading and how the typed
/// value compares.
class VitalValueSection extends StatelessWidget {
  const VitalValueSection({
    super.key,
    required this.type,
    required this.primary,
    required this.secondary,
    required this.lastText,
    required this.onChanged,
  });

  final VitalType type;
  final TextEditingController primary;
  final TextEditingController secondary;

  /// "Last: 120/80 mmHg (yesterday...)" (null = none).
  final String? lastText;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPressure = type == VitalType.bloodPressure;
    final name = VitalsWords.name(l10n, type);
    final target = AddVitalsEntryData.targetFor(type);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                (isPressure
                        ? l10n.vitalsAddValuesBp
                        : l10n.vitalsAddValue(name))
                    .toUpperCase(),
                style: TextStyle(
                  color: AppColors.headerDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: VitalsWords.spacing(context, 0.6),
                ),
              ),
            ),
            if (target != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.vitalsAddTarget(target),
                  key: const Key('vitals-target'),
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 9),
        _ValueField(
          fieldKey: const Key('vitals-primary'),
          label: isPressure ? l10n.vitalsAddSystolic : name,
          controller: primary,
          unit: AddVitalsEntryData.unitFor(type),
          decimal: type == VitalType.weight,
          onChanged: onChanged,
        ),
        if (isPressure) ...[
          const SizedBox(height: 8),
          _ValueField(
            fieldKey: const Key('vitals-secondary'),
            label: l10n.vitalsAddDiastolic,
            controller: secondary,
            unit: 'mmHg',
            onChanged: onChanged,
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            if (lastText != null) ...[
              const Icon(
                Icons.history_rounded,
                color: AppColors.formAccent,
                size: 15,
              ),
              const SizedBox(width: 5),
            ],
            Expanded(
              child: Text(
                lastText ?? '',
                key: const Key('vitals-last'),
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 11,
                ),
              ),
            ),
            _StatusBadge(type: type, primary: primary, secondary: secondary),
          ],
        ),
      ],
    );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.unit,
    required this.onChanged,
    this.decimal = false,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final String unit;
  final bool decimal;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsetsDirectional.fromSTEB(13, 9, 8, 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: VitalsWords.spacing(context, 0.3),
                  ),
                ),
                const SizedBox(height: 2),
                TextField(
                  key: fieldKey,
                  controller: controller,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: decimal,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
                    ),
                  ],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: '--',
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 76),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.formAccent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              unit,
              style: const TextStyle(
                color: AppColors.surface,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.type,
    required this.primary,
    required this.secondary,
  });

  final VitalType type;
  final TextEditingController primary;
  final TextEditingController secondary;

  @override
  Widget build(BuildContext context) {
    final value = double.tryParse(primary.text.trim());
    if (value == null) return const SizedBox.shrink();

    final status = AddVitalsEntryData.valueStatus(
      type,
      value,
      secondary: double.tryParse(secondary.text.trim()),
    );
    final review = status.name == 'review';

    return Container(
      key: const Key('vitals-status'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: review ? AppColors.hintBackground : AppColors.successBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        VitalsWords.status(AppLocalizations.of(context), status),
        style: TextStyle(
          color: review ? AppColors.hintAccent : AppColors.success,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The pulse that may be taken with a blood pressure reading.
class VitalPulseCard extends StatelessWidget {
  const VitalPulseCard({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.error,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vitalsAddPulse.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: VitalsWords.spacing(context, 0.3),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('vitals-pulse'),
                        controller: controller,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: '--',
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'bpm',
                      style: TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.successBackground,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              l10n.vitalsOptional,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// When the reading was taken (it starts at the current time; tap to change).
class VitalTimeSection extends StatelessWidget {
  const VitalTimeSection({super.key, required this.time, required this.onTap});

  final DateTime time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = VitalsWords.isToday(time)
        ? l10n.vitalsChartToday(DateFormat.jm(locale).format(time))
        : DateFormat.yMMMd(locale).add_jm().format(time);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.vitalsAddWhen.toUpperCase(), style: _heading(context)),
        const SizedBox(height: 9),
        InkWell(
          key: const Key('vitals-time'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.formAccent,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.vitalsAddTime.toUpperCase(),
                        style: TextStyle(
                          color: AppColors.formAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: VitalsWords.spacing(context, 0.3),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        text,
                        key: const Key('vitals-time-text'),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.vitalsAddChange,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.edit_outlined,
                  color: AppColors.formAccent,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.vitalsAddTimeNote,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 11),
        ),
      ],
    );
  }
}

/// A short, general tip for taking the measurement.
class VitalTipCard extends StatelessWidget {
  const VitalTipCard({super.key, required this.type});

  final VitalType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = type == VitalType.bloodPressure
        ? '${l10n.vitalsAddTip} ${l10n.vitalsAddTipBp}'
        : l10n.vitalsAddTip;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.successBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.formAccent,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.health_and_safety_outlined,
              color: AppColors.surface,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              key: const Key('vitals-tip'),
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
