/// The languages offered on the Language screen.
library;

import '../../l10n/app_localizations.dart';

/// One display language.
class LanguageOption {
  const LanguageOption({required this.code, required this.label});

  /// ISO language code (saved, and picks the flag).
  final String code;

  /// The name shown, in its own script.
  final String label;
}

class LanguageData {
  LanguageData._();

  /// Native names by language code; add one with each new language.
  static const Map<String, String> _endonyms = {
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'ar': 'العربية (Arabic)',
    'hi': 'हिन्दी (Hindi)',
  };

  /// One entry for each language of the ARB files.
  static List<LanguageOption> get languages => [
    for (final locale in AppLocalizations.supportedLocales)
      LanguageOption(
        code: locale.languageCode,
        label: _endonyms[locale.languageCode] ?? locale.languageCode,
      ),
  ];

  /// Default selected language (design: English).
  static const String defaultCode = 'en';
}
