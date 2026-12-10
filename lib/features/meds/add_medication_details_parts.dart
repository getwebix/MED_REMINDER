import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../core/pill_color.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';

/// The colours of the Add Medication details screen.
class AddMedColors {
  AddMedColors._();

  static const Color navy = Color(0xFF053F5C);
  static const Color teal = Color(0xFF16697A);
  static const Color green = Color(0xFF00694A);
  static const Color background = Color(0xFFF4F8FB);
  static const Color danger = Color(0xFFE53935);
  static const Color line = Color(0xFFE0E0E0);
  static const Color notice = Color(0xFFE8F5EE);
}

/// The strength units offered as chips (the menu has a few more).
const List<String> strengthChipUnits = ['mg', 'mcg', 'ml', 'IU', '%'];
const List<String> strengthMenuUnits = [
  'mg',
  'mcg',
  'g',
  'ml',
  'IU',
  '%',
  'units',
];

/// Pure: "500 MG" -> ("500", "mg"). A strength that is not one number and
/// one known unit ("500 MG / 5 ML") stays whole in the amount, with no unit.
(String, String?) splitStrength(String? text) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return ('', null);
  final m = RegExp(r'^([0-9]+(?:[.,][0-9]+)?)\s*([A-Za-z%]+)$')
      .firstMatch(value);
  if (m != null) {
    final unit = m.group(2)!;
    for (final known in strengthMenuUnits) {
      if (known.toLowerCase() == unit.toLowerCase()) {
        return (m.group(1)!, known);
      }
    }
  }
  return (value, null);
}

/// Pure: the strength to store ("500 mg"), or null when no amount.
String? joinStrength(String amount, String? unit) {
  final a = amount.trim();
  if (a.isEmpty) return null;
  if (unit == null || a.contains(RegExp('[A-Za-z%]'))) return a;
  return '$a $unit';
}

/// Pure: the form tile a stored dose form belongs to ("Oral Tablet" ->
/// tablet); null when it is none of them ("Inhaler").
MedicineType? formTileOf(String? form) {
  final f = form?.trim().toLowerCase() ?? '';
  if (f.isEmpty) return null;
  if (f.contains('capsule')) return MedicineType.capsule;
  if (f.contains('inject')) return MedicineType.injection;
  if (f.contains('drop')) return MedicineType.drops;
  if (f.contains('liquid') ||
      f.contains('solution') ||
      f.contains('syrup') ||
      f.contains('suspension')) {
    return MedicineType.liquid;
  }
  if (f.contains('tablet')) return MedicineType.tablet;
  return null;
}

/// The value stored for a form tile (read back by [medicineTypeFromForm]).
String formValueOf(MedicineType type) => switch (type) {
  MedicineType.tablet => 'Tablet',
  MedicineType.capsule => 'Capsule',
  MedicineType.liquid => 'Liquid',
  MedicineType.drops => 'Drops',
  MedicineType.injection => 'Injection',
};

/// The dark header: back, title, the catalog badge, the profile picture and
/// the step bar.
class AddMedHeader extends StatelessWidget {
  const AddMedHeader({
    super.key,
    required this.title,
    required this.step,
    required this.progress,
    required this.inCatalog,
  });

  final String title;
  final String step;
  final double progress;
  final bool inCatalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppColors.headerDark,
      padding: EdgeInsets.fromLTRB(
        4,
        MediaQuery.paddingOf(context).top + 4,
        16,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (inCatalog) ...[
                Container(
                  key: const Key('add-med-catalog-badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AddMedColors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 12, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        l10n.addMedCatalogBadge.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
              ],
              const AppAvatar(
                size: 36,
                ringColor: Colors.white54,
                ringWidth: 2,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step,
                  key: const Key('add-med-step'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    color: AddMedColors.green,
                    backgroundColor: Colors.white30,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A field label: "Medication name *" with an optional right-hand note.
class AddMedLabel extends StatelessWidget {
  const AddMedLabel(this.text, {super.key, this.required = false, this.note});

  final String text;
  final bool required;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: text,
                children: [
                  if (required)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: AddMedColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AddMedColors.navy,
              ),
            ),
          ),
          if (note != null)
            Text(
              note!,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AddMedColors.teal,
              ),
            ),
        ],
      ),
    );
  }
}

/// The white, teal-bordered input of this screen.
class AddMedInput extends StatelessWidget {
  const AddMedInput({
    super.key,
    required this.controller,
    this.fieldKey,
    this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.trailing,
    this.bold = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final Key? fieldKey;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? trailing;
  final bool bold;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder _border(double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: AddMedColors.teal, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F053F5C),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        style: TextStyle(
          fontSize: bold ? 15 : 13,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          color: AddMedColors.navy,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AddMedColors.navy.withValues(alpha: 0.4),
          ),
          filled: true,
          fillColor: Colors.white,
          border: _border(1.5),
          enabledBorder: _border(1.5),
          focusedBorder: _border(2),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: maxLines > 1 ? 14 : 18,
          ),
          suffixIcon: trailing,
        ),
      ),
    );
  }
}

/// A round 32 px icon button inside the name field (48 px to tap).
class AddMedFieldIcon extends StatelessWidget {
  const AddMedFieldIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: AddMedColors.background,
        fixedSize: const Size(32, 32),
        minimumSize: const Size(32, 32),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(icon, size: 17, color: AddMedColors.teal),
    );
  }
}

/// "mg ⌄": the unit menu beside the strength amount.
class StrengthUnitButton extends StatelessWidget {
  const StrengthUnitButton({
    super.key,
    required this.unit,
    required this.onSelected,
  });

  final String? unit;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: const Key('add-med-unit-menu'),
      tooltip: l10n.addMedUnitMenu,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final u in strengthMenuUnits)
          PopupMenuItem(value: u, child: Text(u)),
      ],
      child: Container(
        width: 76,
        height: 56,
        decoration: BoxDecoration(
          color: AddMedColors.navy,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              unit ?? '—',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

/// The unit chips under the strength (tap the chosen one again to clear).
class StrengthUnitChips extends StatelessWidget {
  const StrengthUnitChips({
    super.key,
    required this.unit,
    required this.onChanged,
  });

  final String? unit;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final u in strengthChipUnits)
          _Chip(
            key: Key('add-med-unit-$u'),
            text: u,
            selected: unit == u,
            onTap: () => onChanged(unit == u ? null : u),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        // 48 px tall to tap, only as wide as the chip.
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected ? AddMedColors.navy : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? AddMedColors.navy : AddMedColors.line,
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? Colors.white : AddMedColors.teal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The form tiles (photo + name) in two columns.
class MedicationFormGrid extends StatelessWidget {
  const MedicationFormGrid({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final MedicineType? selected;
  final ValueChanged<MedicineType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const types = MedicineType.values;
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final type in types)
              SizedBox(
                width: width,
                child: _FormTile(
                  key: Key('add-med-form-${type.name}'),
                  type: type,
                  label: type.label(l10n),
                  selected: selected == type,
                  onTap: () => onChanged(type),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FormTile extends StatelessWidget {
  const _FormTile({
    super.key,
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MedicineType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AddMedColors.navy : AddMedColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Transform.scale(
                            scale: type.photoZoom,
                            child: Image.asset(
                              type.imageAsset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  Icon(type.icon, color: AddMedColors.teal),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? AddMedColors.navy
                              : AddMedColors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: AddMedColors.navy,
                      child: Icon(Icons.check, size: 11, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The pill colour circles (tap the chosen one again to clear).
class PillColorRow extends StatelessWidget {
  const PillColorRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PillColor? selected;
  final ValueChanged<PillColor?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final c in PillColor.values)
            Semantics(
              button: true,
              selected: selected == c,
              label: c.label(l10n),
              excludeSemantics: true,
              child: InkResponse(
                key: Key('add-med-color-${c.name}'),
                onTap: () => onChanged(selected == c ? null : c),
                radius: 24,
                child: SizedBox(
                  width: 44,
                  height: 48,
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected == c
                              ? AddMedColors.navy
                              : Colors.black12,
                          width: selected == c ? 2 : 1,
                        ),
                      ),
                      child: selected == c
                          ? Icon(Icons.check, size: 15, color: c.onColor)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The green note: what is checked when the medicine is saved.
class AddMedSafetyNotice extends StatelessWidget {
  const AddMedSafetyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AddMedColors.notice,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AddMedColors.green, width: 4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user, size: 20, color: AddMedColors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.addMedSafetyTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AddMedColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.addMedSafetyBody,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AddMedColors.teal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
