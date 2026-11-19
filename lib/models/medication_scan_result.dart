import 'drug.dart';

/// What the label scanner hands back: pre-filled medication data.
class MedicationScanResult {
  final String drugName;
  final String strength;
  final String doseForm;
  final String quantity;
  final String directions;
  final Drug? matchedDrug;
  final String rawText;

  const MedicationScanResult({
    required this.drugName,
    required this.strength,
    required this.doseForm,
    required this.quantity,
    required this.directions,
    this.matchedDrug,
    required this.rawText,
  });
}
