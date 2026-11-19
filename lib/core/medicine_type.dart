import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// The kind of medicine a person takes (what the pill looks like).
///
/// One definition for the whole app: the Meds list, Calendar and Inventory all
/// use this, and the label is always in the user's language.
enum MedicineType { tablet, capsule, liquid, drops, injection }

extension MedicineTypeX on MedicineType {
  /// The label in the user's language ("Tablet", "Cápsula", ...).
  String label(AppLocalizations l10n) {
    return switch (this) {
      MedicineType.tablet => l10n.doseFormTablet,
      MedicineType.capsule => l10n.medsFormCapsule,
      MedicineType.liquid => l10n.doseFormLiquid,
      MedicineType.drops => l10n.medsFormDrops,
      MedicineType.injection => l10n.medsFormInjection,
    };
  }

  IconData get icon {
    return switch (this) {
      MedicineType.tablet => Icons.medication_rounded,
      MedicineType.capsule => Icons.medication_outlined,
      MedicineType.liquid => Icons.water_drop_outlined,
      MedicineType.drops => Icons.water_drop_outlined,
      MedicineType.injection => Icons.vaccines_outlined,
    };
  }
}

/// Reads a stored dose form ("Capsule", "capsule ", null) as a [MedicineType].
/// Anything unknown is a tablet.
MedicineType medicineTypeFromForm(String? form) {
  return switch (form?.trim().toLowerCase()) {
    'capsule' => MedicineType.capsule,
    'liquid' => MedicineType.liquid,
    'drops' => MedicineType.drops,
    'injection' => MedicineType.injection,
    _ => MedicineType.tablet,
  };
}

/// The label of [type] in the user's language.
String medicineTypeLabel(AppLocalizations l10n, MedicineType type) =>
    type.label(l10n);

/// The icon of [type].
IconData medicineTypeIcon(MedicineType type) => type.icon;
