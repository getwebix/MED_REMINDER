import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/services/app_lock_service.dart';
import 'package:med_remind_app/features/settings/privacy_security_screen.dart';
import 'package:med_remind_app/features/settings/privacy_security_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/app_toggle_switch.dart';

class FakePrivacy implements PrivacySource {
  FakePrivacy({this.lockOn = false, this.aiGiven = false});

  bool lockOn;
  bool aiGiven;
  Object? aiLoadError;
  Object? withdrawError;
  AppLockEnableResult enableResult = AppLockEnableResult.enabled;
  bool disableOk = true;
  int enables = 0;
  int disables = 0;
  int withdraws = 0;

  @override
  bool get lockEnabled => lockOn;

  @override
  Future<AppLockEnableResult> enableLock(String reason) async {
    enables++;
    if (enableResult == AppLockEnableResult.enabled) lockOn = true;
    return enableResult;
  }

  @override
  Future<bool> disableLock(String reason) async {
    disables++;
    if (disableOk) lockOn = false;
    return disableOk;
  }

  @override
  Future<bool> aiConsentGiven() async {
    if (aiLoadError != null) throw aiLoadError!;
    return aiGiven;
  }

  @override
  Future<void> withdrawAiConsent() async {
    withdraws++;
    if (withdrawError != null) throw withdrawError!;
    aiGiven = false;
  }
}

class Legal {
  final opened = <String>[];
}

Future<Legal> open(
  WidgetTester t,
  FakePrivacy source, {
  String language = 'en',
  double w = 390,
  double h = 1400,
  bool? consentAnswer = true,
}) async {
  final legal = Legal();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PrivacySecurityScreen(
        source: source,
        consentPage: () => Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              key: const Key('consent-answer'),
              onPressed: () => Navigator.of(context).pop(consentAnswer),
              child: const Text('answer'),
            ),
          ),
        ),
        showLegal: (_, id) => legal.opened.add(id),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return legal;
}

bool on(WidgetTester t, String key) =>
    t.widget<AppToggleSwitch>(find.byKey(Key(key))).value;

Future<void> tapKey(WidgetTester t, String key) async {
  final finder = find.byKey(Key(key));
  await t.ensureVisible(finder);
  await t.pump();
  await t.tap(finder);
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  group('what it shows', () {
    testWidgets('the lock and the assistant reflect the real state', (t) async {
      await open(t, FakePrivacy(lockOn: true, aiGiven: true));
      expect(on(t, 'privacy-lock-switch'), isTrue);
      expect(on(t, 'ai-consent-switch'), isTrue);
    });

    testWidgets('both off by default', (t) async {
      await open(t, FakePrivacy());
      expect(on(t, 'privacy-lock-switch'), isFalse);
      expect(on(t, 'ai-consent-switch'), isFalse);
    });

    testWidgets('nothing made up: no devices, no encryption claims', (t) async {
      await open(t, FakePrivacy());
      for (final text in [
        'iPhone',
        'iPad',
        'SESSIONS',
        'Sessions',
        'CURRENT',
        'Last active',
        'signed out securely',
        'encrypted',
        'zero-knowledge',
        'never sold',
        'HIPAA',
        'coming soon',
        'Face ID',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
    });
  });

  group('app lock', () {
    testWidgets('turning it on works when the phone proves it', (t) async {
      final src = FakePrivacy();
      await open(t, src);
      await tapKey(t, 'privacy-lock-switch');
      expect(src.enables, 1);
      expect(on(t, 'privacy-lock-switch'), isTrue);
    });

    testWidgets('a phone with no screen lock: says so, stays off', (t) async {
      final src = FakePrivacy()..enableResult = AppLockEnableResult.unsupported;
      await open(t, src);
      await tapKey(t, 'privacy-lock-switch');
      expect(on(t, 'privacy-lock-switch'), isFalse);
      expect(find.textContaining('Set up a screen lock'), findsOneWidget);
    });

    testWidgets('not verified: says so, stays off', (t) async {
      final src = FakePrivacy()..enableResult = AppLockEnableResult.failed;
      await open(t, src);
      await tapKey(t, 'privacy-lock-switch');
      expect(on(t, 'privacy-lock-switch'), isFalse);
      expect(find.textContaining("Couldn't verify"), findsOneWidget);
    });

    testWidgets('turning it off needs the same proof', (t) async {
      final src = FakePrivacy(lockOn: true);
      await open(t, src);
      await tapKey(t, 'privacy-lock-switch');
      expect(src.disables, 1);
      expect(on(t, 'privacy-lock-switch'), isFalse);
    });

    testWidgets('turning it off without proof: it stays on', (t) async {
      final src = FakePrivacy(lockOn: true)..disableOk = false;
      await open(t, src);
      await tapKey(t, 'privacy-lock-switch');
      expect(on(t, 'privacy-lock-switch'), isTrue);
      expect(find.textContaining("Couldn't verify"), findsOneWidget);
    });
  });

  group('AI assistant permission', () {
    testWidgets('turning on opens the consent page; agreeing turns it on', (
      t,
    ) async {
      await open(t, FakePrivacy());
      await tapKey(t, 'ai-consent-switch');
      await t.tap(find.byKey(const Key('consent-answer')));
      await t.pumpAndSettle();
      expect(on(t, 'ai-consent-switch'), isTrue);
    });

    testWidgets('going back from the consent page leaves it off', (t) async {
      await open(t, FakePrivacy(), consentAnswer: null);
      await tapKey(t, 'ai-consent-switch');
      await t.tap(find.byKey(const Key('consent-answer')));
      await t.pumpAndSettle();
      expect(on(t, 'ai-consent-switch'), isFalse);
    });

    testWidgets('declining on the consent page leaves it off', (t) async {
      await open(t, FakePrivacy(), consentAnswer: false);
      await tapKey(t, 'ai-consent-switch');
      await t.tap(find.byKey(const Key('consent-answer')));
      await t.pumpAndSettle();
      expect(on(t, 'ai-consent-switch'), isFalse);
    });

    testWidgets('turning off takes the permission back and says so', (t) async {
      final src = FakePrivacy(aiGiven: true);
      await open(t, src);
      await tapKey(t, 'ai-consent-switch');
      expect(src.withdraws, 1);
      expect(on(t, 'ai-consent-switch'), isFalse);
      expect(find.text('AI assistant is turned off'), findsOneWidget);
    });

    testWidgets('a failure to take it back: it stays on and says so', (
      t,
    ) async {
      final src = FakePrivacy(aiGiven: true)..withdrawError = Exception('raw');
      await open(t, src);
      await tapKey(t, 'ai-consent-switch');
      expect(on(t, 'ai-consent-switch'), isTrue);
      expect(find.textContaining('Could not save your choice'), findsOneWidget);
      expect(find.textContaining('raw'), findsNothing);
    });

    testWidgets('the choice cannot be read: shown off, still usable', (
      t,
    ) async {
      final src = FakePrivacy()..aiLoadError = Exception('offline');
      await open(t, src);
      expect(on(t, 'ai-consent-switch'), isFalse);
      await tapKey(t, 'ai-consent-switch');
      expect(find.byKey(const Key('consent-answer')), findsOneWidget);
    });
  });

  group('the policy and the terms', () {
    testWidgets('each row opens its real text', (t) async {
      final legal = await open(t, FakePrivacy());
      await tapKey(t, 'privacy-policy');
      await tapKey(t, 'privacy-terms');
      expect(legal.opened, ['privacy', 'terms']);
      expect(find.textContaining('coming soon'), findsNothing);
    });
  });

  group('5 languages, all sizes', () {
    const english = [
      'Privacy & Security',
      'App lock',
      'AI assistant',
      'Privacy Policy',
      'Terms of Service',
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
          await open(
            t,
            FakePrivacy(),
            language: code,
            w: size.width,
            h: size.height,
          );
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -3000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final word in english) {
              expect(find.text(word), findsNothing, reason: word);
            }
          }
        });
      }
    }
  });
}
