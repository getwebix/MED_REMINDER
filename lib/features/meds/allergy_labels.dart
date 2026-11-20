import '../../l10n/app_localizations.dart';
import 'allergies_data.dart';

/// The words of an allergy, in the person's language.
class AllergyLabels {
  const AllergyLabels._();

  static String severity(AppLocalizations l10n, AllergySeverity severity) {
    return switch (severity) {
      AllergySeverity.mild => l10n.allergySeverityMild,
      AllergySeverity.moderate => l10n.allergySeverityModerate,
      AllergySeverity.high => l10n.allergySeverityHigh,
    };
  }

  /// "Severity: High" or "Severity: High — rash, swelling".
  static String summary(AppLocalizations l10n, AllergyRecord record) {
    final level = severity(l10n, record.severity);
    final symptoms = record.symptoms.trim();
    if (symptoms.isEmpty) return l10n.allergiesSeverityLine(level);
    return l10n.allergiesSeverityWithSymptoms(level, symptoms);
  }
}
