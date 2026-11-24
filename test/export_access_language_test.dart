import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/accessibility/accessibility_controller.dart';
import 'package:med_remind_app/core/locale/locale_controller.dart';
import 'package:med_remind_app/features/settings/accessibility_screen.dart';
import 'package:med_remind_app/features/settings/data_export_screen.dart';
import 'package:med_remind_app/features/settings/language_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> show(
  WidgetTester t,
  Widget screen, {
  String language = 'en',
  double w = 390,
  double h = 1800,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

class Shared {
  final files = <File>[];
  final subjects = <String>[];
}

Widget exportScreen(
  Shared shared, {
  Object? failWith,
  Completer<void>? gate,
  String? email = 'amina@example.com',
}) {
  return DataExportScreen(
    accountEmail: email,
    createFile: () async {
      if (gate != null) await gate.future;
      if (failWith != null) throw failWith;
      return File('export.zip');
    },
    shareFile: (file, subject) async {
      shared.files.add(file);
      shared.subjects.add(subject);
    },
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocaleController.instance.setLocaleCode('en');
    await AccessibilityController.instance.setTextSizeIndex(
      AccessibilityController.defaultIndex,
    );
  });

  group('Data Export', () {
    testWidgets('says what it makes and shows the account', (t) async {
      await show(t, exportScreen(Shared()));
      expect(find.text('Export All My Data'), findsOneWidget);
      expect(find.byKey(const Key('export-button')), findsOneWidget);
      expect(
        t.widget<Text>(find.byKey(const Key('export-account'))).data,
        contains('amina@example.com'),
      );
    });

    testWidgets('no "last export: never" before any export (it is not kept)', (
      t,
    ) async {
      await show(t, exportScreen(Shared()));
      expect(find.byKey(const Key('export-last')), findsNothing);
      expect(find.textContaining('Never'), findsNothing);
    });

    testWidgets('creating an export shares it and then says so', (t) async {
      final shared = Shared();
      await show(t, exportScreen(shared));
      await t.tap(find.byKey(const Key('export-button')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(shared.files, hasLength(1));
      expect(shared.subjects.single, 'Data Export');
      expect(find.text('Export Ready!'), findsOneWidget);
      expect(find.byKey(const Key('export-last')), findsOneWidget);
      expect(find.text('Create Again'), findsOneWidget);
    });

    testWidgets('a failure: localized message, nothing shared', (t) async {
      final shared = Shared();
      await show(
        t,
        exportScreen(shared, failWith: Exception('raw firestore')),
        language: 'fr',
      );
      await t.tap(find.byKey(const Key('export-button')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(shared.files, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('firestore'), findsNothing);
      expect(find.text('Export Ready!'), findsNothing);
    });

    testWidgets('a second tap while preparing makes one export', (t) async {
      final gate = Completer<void>();
      final shared = Shared();
      var made = 0;
      await show(
        t,
        DataExportScreen(
          accountEmail: 'a@b.c',
          createFile: () async {
            made++;
            await gate.future;
            return File('export.zip');
          },
          shareFile: (f, s) async => shared.files.add(f),
        ),
      );
      await t.tap(find.byKey(const Key('export-button')));
      await t.pump();
      await t.tap(find.byKey(const Key('export-button')));
      await t.pump();
      expect(made, 1);
      expect(find.text('Preparing your data...'), findsOneWidget);
      gate.complete();
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
    });
  });

  group('Accessibility', () {
    testWidgets('only the text size, which is real', (t) async {
      await show(t, const AccessibilityScreen());
      expect(find.byKey(const Key('a11y-size-0')), findsOneWidget);
      expect(find.byKey(const Key('a11y-size-3')), findsOneWidget);
      for (final text in [
        'High Contrast',
        'Simplified',
        'Senior',
        'Voice',
        'say',
        'LIVE PREVIEW',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
    });

    testWidgets('it starts on the saved size', (t) async {
      await AccessibilityController.instance.setTextSizeIndex(1);
      await show(t, const AccessibilityScreen());
      final selected = t.getSemantics(find.byKey(const Key('a11y-size-1')));
      expect(
        selected.flagsCollection.isSelected.toString(),
        contains('isTrue'),
      );
    });

    for (final i in [0, 1, 2, 3]) {
      testWidgets('choosing size $i applies it to the whole app', (t) async {
        await AccessibilityController.instance.setTextSizeIndex(i == 0 ? 3 : 0);
        await show(t, const AccessibilityScreen());
        await t.tap(find.byKey(Key('a11y-size-$i')));
        await t.pump();
        expect(AccessibilityController.instance.textSizeIndex, i);
      });
    }

    testWidgets('the sizes have names in the language', (t) async {
      await show(t, const AccessibilityScreen(), language: 'es');
      expect(find.text('Pequeño'), findsOneWidget);
      expect(find.text('Muy grande'), findsOneWidget);
    });
  });

  group('Language', () {
    testWidgets('lists the five languages with the current one ticked', (
      t,
    ) async {
      await show(t, const LanguageScreen());
      for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
        expect(find.byKey(Key('language-$code')), findsOneWidget);
      }
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('no made-up "device default: English (US)" line', (t) async {
      await show(t, const LanguageScreen());
      expect(find.textContaining('English - US'), findsNothing);
      expect(find.textContaining('Device default'), findsNothing);
    });

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('choosing $code changes the app language', (t) async {
        await show(t, const LanguageScreen());
        await t.tap(find.byKey(Key('language-$code')));
        await t.pump();
        expect(LocaleController.instance.localeCode, code);
      });
    }
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        final name = '$code ${size.width.toInt()}x${size.height.toInt()}';

        for (final entry in <String, Widget Function()>{
          'export': () => exportScreen(Shared()),
          'accessibility': () => const AccessibilityScreen(),
          'language': () => const LanguageScreen(),
        }.entries) {
          testWidgets('${entry.key} $name', (t) async {
            await show(
              t,
              entry.value(),
              language: code,
              w: size.width,
              h: size.height,
            );
            expect(t.takeException(), isNull);
            await t.drag(
              find.byType(SingleChildScrollView).first,
              const Offset(0, -3000),
            );
            await t.pump();
            expect(t.takeException(), isNull);
            if (code != 'en') {
              final english = switch (entry.key) {
                'export' => [
                  'Export All My Data',
                  'Create Export',
                  "What's Included",
                ],
                'accessibility' => [
                  'Text size',
                  'Small',
                  'Medium',
                  'Large',
                  'Extra large',
                ],
                _ => ['Language'],
              };
              for (final word in english) {
                expect(find.text(word), findsNothing, reason: word);
              }
            }
          });
        }
      }
    }
  });
}
