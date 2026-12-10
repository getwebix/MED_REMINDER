import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// The colour of a pill, as chosen on Add Medication (stored by [name]).
enum PillColor { white, yellow, pink, blue, orange, red, green }

extension PillColorX on PillColor {
  Color get color => switch (this) {
    PillColor.white => const Color(0xFFFFFFFF),
    PillColor.yellow => const Color(0xFFFEF08A),
    PillColor.pink => const Color(0xFFFBCFE8),
    PillColor.blue => const Color(0xFFBAE6FD),
    PillColor.orange => const Color(0xFFFED7AA),
    PillColor.red => const Color(0xFFFECACA),
    PillColor.green => const Color(0xFF00694A),
  };

  /// Light swatches need a dark tick on top, the green one a white tick.
  Color get onColor =>
      this == PillColor.green ? Colors.white : const Color(0xFF053F5C);

  String label(AppLocalizations l10n) => switch (this) {
    PillColor.white => l10n.pillColorWhite,
    PillColor.yellow => l10n.pillColorYellow,
    PillColor.pink => l10n.pillColorPink,
    PillColor.blue => l10n.pillColorBlue,
    PillColor.orange => l10n.pillColorOrange,
    PillColor.red => l10n.pillColorRed,
    PillColor.green => l10n.pillColorGreen,
  };
}

/// A stored colour name as a [PillColor]; null when none or unknown.
PillColor? pillColorFrom(String? name) {
  for (final c in PillColor.values) {
    if (c.name == name) return c;
  }
  return null;
}
