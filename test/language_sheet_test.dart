import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/settings/language_sheet.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

/// An app whose language follows [locale], like main.dart does.
Widget app(ValueNotifier<Locale> locale, List<String> set) {
  return ValueListenableBuilder<Locale>(
    valueListenable: locale,
    builder: (context, value, _) => MaterialApp(
      locale: value,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: LanguageChip(
            setLanguage: (code) async {
              set.add(code);
              locale.value = Locale(code);
            },
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the chip shows the current language', (t) async {
    await t.pumpWidget(app(ValueNotifier(const Locale('fr')), []));
    expect(find.text('FR'), findsOneWidget);
    expect(find.byKey(const Key('language-flag-fr')), findsOneWidget);
  });

  testWidgets('tap opens the sheet with every language, current ticked', (
    t,
  ) async {
    await t.pumpWidget(app(ValueNotifier(const Locale('en')), []));
    await t.tap(find.byKey(const Key('language-chip')));
    await t.pumpAndSettle();
    for (final l in AppLocalizations.supportedLocales) {
      expect(
        find.byKey(Key('language-sheet-${l.languageCode}')),
        findsOneWidget,
      );
    }
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('choosing a language applies it and closes the sheet', (t) async {
    final set = <String>[];
    await t.pumpWidget(app(ValueNotifier(const Locale('en')), set));
    await t.tap(find.byKey(const Key('language-chip')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('language-sheet-ar')));
    await t.pumpAndSettle();
    expect(set, ['ar']);
    expect(find.byKey(const Key('language-sheet-ar')), findsNothing);
    expect(find.text('AR'), findsOneWidget);
    // Arabic is right-to-left.
    final dir = Directionality.of(
      t.element(find.byKey(const Key('language-chip'))),
    );
    expect(dir, TextDirection.rtl);
  });

  testWidgets('choosing the current language changes nothing', (t) async {
    final set = <String>[];
    await t.pumpWidget(app(ValueNotifier(const Locale('en')), set));
    await t.tap(find.byKey(const Key('language-chip')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('language-sheet-en')));
    await t.pumpAndSettle();
    expect(set, isEmpty);
  });

  testWidgets('screen readers hear what the chip does', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(app(ValueNotifier(const Locale('es')), []));
    expect(find.bySemanticsLabel(RegExp('Español')), findsOneWidget);
    handle.dispose();
  });
}
