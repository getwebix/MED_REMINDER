/// What the interaction warning screen shows. The words come from the app
/// language (ARB files); only the facts live here.
library;

/// How serious a known interaction is.
enum InteractionSeverity { moderate, severe }

/// What the person chose on the warning screen.
enum InteractionWarningAction { proceed, goBack }

/// Why the warning is shown.
enum InteractionWarningKind { interaction, duplicate, allergy }

class InteractionWarningData {
  const InteractionWarningData({
    required this.kind,
    required this.drugName,
    this.severity = InteractionSeverity.moderate,
    this.others = const [],
  });

  /// "Already in your list" for [drugName].
  const InteractionWarningData.duplicate(this.drugName)
    : kind = InteractionWarningKind.duplicate,
      severity = InteractionSeverity.moderate,
      others = const [];

  /// A medicine whose name matches an allergy on file ([allergens] are the
  /// allergens as the person wrote them).
  const InteractionWarningData.allergy(this.drugName, List<String> allergens)
    : kind = InteractionWarningKind.allergy,
      severity = InteractionSeverity.severe,
      others = allergens;

  final InteractionWarningKind kind;

  /// The medicine being added.
  final String drugName;

  final InteractionSeverity severity;

  /// The medicines it interacts with, or the allergens it matches (empty for a
  /// duplicate).
  final List<String> others;
}
