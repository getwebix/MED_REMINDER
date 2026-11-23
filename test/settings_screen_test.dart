import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/locale/locale_controller.dart';
import 'package:med_remind_app/features/settings/settings_data.dart';
import 'package:med_remind_app/features/settings/settings_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Harness {
  final signOuts = <int>[];
  Object? signOutError;
}

Future<Harness> open(
  WidgetTester t, {
  String language = 'en',
  String? email = 'tester@example.com',
  double w = 390,
  double h = 1400,
  Harness? harness,
}) async {
  final hx = harness ?? Harness();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(
        emailOf: () => email,
        signOut: () async {
          hx.signOuts.add(1);
          if (hx.signOutError != null) throw hx.signOutError!;
        },
        pageFor: (id) => Scaffold(body: Text('page-$id')),
        signedOutPage: () => const Scaffold(body: Text('signed-out-home')),
      ),
    ),
  );
  await t.pump();
  return hx;
}

const rowIds = [
  'notifications',
  'language',
  'accessibility',
  'allergies',
  'community',
  'privacySecurity',
  'subscription',
  'dataExport',
  'helpSupport',
  'about',
];

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocaleController.instance.setLocaleCode('en');
  });

  group('what it shows', () {
    testWidgets('every row of the menu is there', (t) async {
      await open(t);
      for (final id in rowIds) {
        expect(find.byKey(Key('settings-row-$id')), findsOneWidget, reason: id);
      }
      expect(SettingsData.groups.expand((g) => g.items), hasLength(10));
    });

    testWidgets('the signed-in email is shown', (t) async {
      await open(t, email: 'a.b@example.com');
      expect(find.text('a.b@example.com'), findsOneWidget);
    });

    testWidgets('no email: nothing is made up', (t) async {
      await open(t, email: null);
      expect(find.byKey(const Key('settings-email')), findsNothing);
      expect(find.textContaining('@'), findsNothing);
    });

    testWidgets('no claims that cannot be proven', (t) async {
      await open(t);
      expect(find.textContaining('HIPAA'), findsNothing);
      expect(find.textContaining('Encrypted'), findsNothing);
      expect(find.textContaining('Caregiver Sync'), findsNothing);
      expect(find.textContaining('Chime'), findsNothing);
    });

    testWidgets('the footer shows the real version', (t) async {
      await open(t);
      expect(find.byKey(const Key('settings-footer')), findsOneWidget);
      expect(find.textContaining('v1.0.0'), findsWidgets);
    });
  });

  group('pictures at the start of the rows', () {
    Finder imageIn(String id) => find.descendant(
      of: find.byKey(Key('settings-leading-$id')),
      matching: find.byType(Image),
    );

    testWidgets('rows with a picture in the assets show it', (t) async {
      await open(t);
      for (final entry in {
        'notifications': 'assets/images/notification_bell.png',
        'allergies': 'assets/images/allergys.png',
        'community': 'assets/images/family.png',
      }.entries) {
        final image = t.widget<Image>(imageIn(entry.key));
        final provider = image.image is ResizeImage
            ? (image.image as ResizeImage).imageProvider
            : image.image;
        expect((provider as AssetImage).assetName, entry.value);
      }
    });

    testWidgets('rows without a picture keep their icon', (t) async {
      await open(t);
      for (final id in [
        'accessibility',
        'privacySecurity',
        'subscription',
        'dataExport',
        'helpSupport',
        'about',
      ]) {
        expect(imageIn(id), findsNothing, reason: id);
        expect(
          find.descendant(
            of: find.byKey(Key('settings-leading-$id')),
            matching: find.byType(Icon),
          ),
          findsOneWidget,
          reason: id,
        );
      }
    });

    for (final entry in {
      'en': 'assets/images/english_flag.png',
      'es': 'assets/images/spainish_flag.png',
      'fr': 'assets/images/france_flag.jpg',
      'ar': 'assets/images/arabic_flag.jpg',
      'hi': 'assets/images/indian_flag.png',
    }.entries) {
      testWidgets('the Language row shows the ${entry.key} flag', (t) async {
        await LocaleController.instance.setLocaleCode(entry.key);
        await open(t, language: entry.key);
        final image = t.widget<Image>(
          find.descendant(
            of: find.byKey(const Key('settings-leading-flag')),
            matching: find.byType(Image),
          ),
        );
        expect((image.image as AssetImage).assetName, entry.value);
      });
    }

    testWidgets('the flag follows a change of language while open', (t) async {
      await open(t);
      expect(find.byKey(const Key('language-flag-en')), findsOneWidget);
      await LocaleController.instance.setLocaleCode('fr');
      await t.pump();
      expect(find.byKey(const Key('language-flag-fr')), findsOneWidget);
    });
  });

  group('the language row says the real language', () {
    for (final entry in {
      'en': 'English',
      'es': 'Español',
      'fr': 'Français',
      'ar': 'العربية (Arabic)',
      'hi': 'हिन्दी (Hindi)',
    }.entries) {
      testWidgets(entry.key, (t) async {
        await LocaleController.instance.setLocaleCode(entry.key);
        await open(t, language: entry.key);
        final text = t.widget<Text>(
          find.byKey(const Key('settings-trailing-language')),
        );
        expect(text.data, entry.value);
      });
    }

    testWidgets('it follows a change of language while open', (t) async {
      await open(t);
      expect(
        t
            .widget<Text>(find.byKey(const Key('settings-trailing-language')))
            .data,
        'English',
      );
      await LocaleController.instance.setLocaleCode('fr');
      await t.pump();
      expect(
        t
            .widget<Text>(find.byKey(const Key('settings-trailing-language')))
            .data,
        'Français',
      );
    });
  });

  group('the rows open their pages', () {
    for (final id in rowIds) {
      testWidgets(id, (t) async {
        await open(t);
        await t.ensureVisible(find.byKey(Key('settings-row-$id')));
        await t.pump();
        await t.tap(find.byKey(Key('settings-row-$id')));
        await t.pumpAndSettle();
        expect(find.text('page-$id'), findsOneWidget);
      });
    }

    testWidgets('no row is a "coming soon" dead end', (t) async {
      await open(t);
      await t.tap(find.byKey(const Key('settings-row-allergies')));
      await t.pumpAndSettle();
      expect(find.textContaining('coming soon'), findsNothing);
    });
  });

  group('log out', () {
    testWidgets('Cancel keeps the person signed in', (t) async {
      final hx = await open(t);
      await t.ensureVisible(find.byKey(const Key('settings-logout')));
      await t.pump();
      await t.tap(find.byKey(const Key('settings-logout')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('settings-logout-cancel')));
      await t.pumpAndSettle();
      expect(hx.signOuts, isEmpty);
      expect(find.text('signed-out-home'), findsNothing);
    });

    testWidgets('Confirm signs out and goes to the start', (t) async {
      final hx = await open(t);
      await t.ensureVisible(find.byKey(const Key('settings-logout')));
      await t.pump();
      await t.tap(find.byKey(const Key('settings-logout')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('settings-logout-confirm')));
      await t.pumpAndSettle();
      expect(hx.signOuts, hasLength(1));
      expect(find.text('signed-out-home'), findsOneWidget);
    });

    testWidgets('a failed sign out says so, in the language, and stays', (
      t,
    ) async {
      final hx = Harness()..signOutError = Exception('boom: raw details');
      await open(t, language: 'es', harness: hx);
      await t.ensureVisible(find.byKey(const Key('settings-logout')));
      await t.pump();
      await t.tap(find.byKey(const Key('settings-logout')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('settings-logout-confirm')));
      await t.pumpAndSettle();
      expect(find.text('signed-out-home'), findsNothing);
      expect(
        find.text('No se pudo cerrar la sesión. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
    });
  });

  group('5 languages, all sizes', () {
    const english = [
      'Settings',
      'PREFERENCES',
      'ACCOUNT & PLAN',
      'SUPPORT & LEGAL',
      'Notifications',
      'Language',
      'Accessibility',
      'Allergies',
      'Privacy & Security',
      'Subscription',
      'Data Export',
      'Help & Support',
      'About',
      'Log Out',
    ];
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          await LocaleController.instance.setLocaleCode(code);
          await open(
            t,
            language: code,
            w: size.width,
            h: size.height,
            email: 'a.very.long.email.address.for.testing@example-company.com',
          );
          expect(t.takeException(), isNull);
          // Scroll to the end so the lower rows are laid out too.
          await t.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -2000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final word in english) {
              // French spells these two the same as English.
              if (code == 'fr' &&
                  const ['Notifications', 'Allergies'].contains(word)) {
                continue;
              }
              expect(find.text(word), findsNothing, reason: word);
            }
          }
        });
      }
    }
  });
}
