import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/locale/locale_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/language_flag.dart';
import 'language_data.dart';

/// Sets the app language (the whole app follows [LocaleController]).
typedef LanguageSetter = Future<void> Function(String code);

/// A small "flag + EN" chip that opens [LanguageSheet]; for screens shown
/// before sign-in, where Settings cannot be reached.
class LanguageChip extends StatelessWidget {
  const LanguageChip({super.key, this.setLanguage});

  /// Defaults to [LocaleController.setLocaleCode].
  final LanguageSetter? setLanguage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final current = LanguageData.languages.firstWhere(
      (l) => l.code == code,
      orElse: () => LanguageData.languages.first,
    );

    return Semantics(
      button: true,
      label: '${l10n.languageTitle}: ${current.label}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.formAccentSoft,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.shareBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('language-chip'),
          onTap: () => LanguageSheet.show(context, setLanguage: setLanguage),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 10, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LanguageFlagImage(code: current.code, size: 22),
                  const SizedBox(width: 6),
                  Text(
                    current.code.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.formAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.formAccent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The list of languages; a tap applies it at once and closes the sheet.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key, required this.setLanguage});

  final LanguageSetter setLanguage;

  static Future<void> show(
    BuildContext context, {
    LanguageSetter? setLanguage,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => LanguageSheet(
        setLanguage:
            setLanguage ?? LocaleController.instance.chooseBeforeSignIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = Localizations.localeOf(context).languageCode;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.languageTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.languageNote,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            for (final language in LanguageData.languages)
              Semantics(
                selected: language.code == selected,
                child: ListTile(
                  key: Key('language-sheet-${language.code}'),
                  minTileHeight: 56,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: language.code == selected
                      ? AppColors.formAccentSoft
                      : null,
                  leading: LanguageFlagImage(code: language.code, size: 32),
                  title: Text(
                    language.label,
                    style: TextStyle(
                      color: AppColors.formAccent,
                      fontWeight: language.code == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: language.code == selected
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.formAccent,
                        )
                      : null,
                  onTap: () async {
                    Navigator.of(context).pop();
                    if (language.code != selected) {
                      await setLanguage(language.code);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
