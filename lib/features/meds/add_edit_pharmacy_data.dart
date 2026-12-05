import 'pharmacy_info_data.dart';

/// What the Add / Edit Pharmacy form gives back when the person saves.
class AddEditPharmacyResult {
  const AddEditPharmacyResult({
    this.pharmacyId,
    required this.name,
    required this.phone,
    this.address,
    required this.linkedMedicationIds,
    this.isPrimary = false,
  });

  /// null: a new pharmacy. Otherwise: the pharmacy that was changed.
  final String? pharmacyId;

  final String name;
  final String phone;
  final String? address;
  final List<String> linkedMedicationIds;

  /// The person wants this to be the primary pharmacy.
  final bool isPrimary;

  bool get isEdit => pharmacyId != null;
}

/// What is wrong with a field, as a code: the screen says it in the person's
/// language.
enum PharmacyFieldProblem { nameEmpty, nameShort, phoneEmpty, phoneShort }

class AddEditPharmacyData {
  AddEditPharmacyData._();

  /// The most the stock rules accept for each field.
  static const int maxName = 120;
  static const int maxPhone = 40;
  static const int maxAddress = 300;

  static Set<String> initialSelectedMedicationIds(PharmacyInfoData? pharmacy) {
    if (pharmacy == null) {
      return <String>{};
    }

    return pharmacy.linkedMedicationIds.toSet();
  }

  static PharmacyFieldProblem? nameProblem(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return PharmacyFieldProblem.nameEmpty;
    if (name.length < 2) return PharmacyFieldProblem.nameShort;
    return null;
  }

  static PharmacyFieldProblem? phoneProblem(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return PharmacyFieldProblem.phoneEmpty;

    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 7) return PharmacyFieldProblem.phoneShort;
    return null;
  }
}
