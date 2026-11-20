import '../../l10n/app_localizations.dart';
import 'side_effects_data.dart';

/// The words of a side effect, in the person's language.
class SideEffectLabels {
  const SideEffectLabels._();

  static String level(AppLocalizations l10n, SideEffectSeverityLevel level) {
    return switch (level) {
      SideEffectSeverityLevel.mild => l10n.sideEffectSeverityMild,
      SideEffectSeverityLevel.moderate => l10n.sideEffectSeverityModerate,
      SideEffectSeverityLevel.severe => l10n.sideEffectSeveritySevere,
    };
  }

  /// "Moderate (3/5)".
  static String severity(AppLocalizations l10n, SideEffectEntry entry) {
    return l10n.sideEffectSeverityLabel(
      level(l10n, entry.level),
      entry.severity,
    );
  }
}
