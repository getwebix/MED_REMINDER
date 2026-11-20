library;

/// How strong a person's reaction to an allergen is.
enum AllergySeverity { mild, moderate, high }

/// What kind of allergen it is (decides the icon on the card).
enum AllergyCategory { medication, food, environmental, other }

/// One allergy of one profile, as stored in Firestore under
/// `profiles/{profileId}/allergies/{id}`.
class AllergyRecord {
  const AllergyRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.severity,
    required this.symptoms,
    required this.addedAt,
  });

  /// Reads a Firestore document. Unknown or missing values fall back to the
  /// safest reading: an unknown severity is treated as moderate and an unknown
  /// category as medication, so a damaged document still shows up in the list.
  factory AllergyRecord.fromMap(
    String id,
    Map<String, dynamic> data, {
    required DateTime Function() now,
  }) {
    return AllergyRecord(
      id: id,
      name: _text(data['name']) ?? '',
      category: categoryFromName(_text(data['category'])),
      severity: severityFromName(_text(data['severity'])),
      symptoms: _text(data['symptoms']) ?? '',
      // A document that was just written has no server time yet.
      addedAt: _asDate(data['addedAt']) ?? now(),
    );
  }

  static AllergySeverity severityFromName(String? value) {
    return switch (value) {
      'high' => AllergySeverity.high,
      'mild' => AllergySeverity.mild,
      _ => AllergySeverity.moderate,
    };
  }

  static AllergyCategory categoryFromName(String? value) {
    return switch (value) {
      'food' => AllergyCategory.food,
      'environmental' => AllergyCategory.environmental,
      'other' => AllergyCategory.other,
      _ => AllergyCategory.medication,
    };
  }

  static String? _text(Object? value) => value is String ? value : null;

  static DateTime? _asDate(Object? value) {
    if (value == null) return null;
    // Firestore's Timestamp has toDate(); a plain DateTime or an ISO string
    // can appear in older documents.
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }

  final String id;

  /// For example Penicillin, Peanuts, Latex.
  final String name;

  final AllergyCategory category;
  final AllergySeverity severity;

  /// For example "rash, swelling".
  final String symptoms;

  final DateTime addedAt;

  String get severityName {
    switch (severity) {
      case AllergySeverity.mild:
        return 'Mild';
      case AllergySeverity.moderate:
        return 'Moderate';
      case AllergySeverity.high:
        return 'High';
    }
  }

  /// For example "Severity: High — rash, swelling".
  String get severitySummary {
    final normalized = symptoms.trim();

    if (normalized.isEmpty) {
      return 'Severity: $severityName';
    }

    return 'Severity: $severityName — $normalized';
  }
}
