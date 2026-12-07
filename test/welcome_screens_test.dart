import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/welcome_seen.dart';
import 'package:med_remind_app/features/auth/login_screen.dart';
import 'package:med_remind_app/features/onboarding/onboarding_screen.dart';
import 'package:med_remind_app/features/onboarding/signed_out_start.dart';
import 'package:med_remind_app/features/onboarding/splash_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child, [String lang = 'en']) => MaterialApp(
  locale: Locale(lang),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

Widget _slides() => OnboardingScreen(
  signUpBuilder: (_) => const Scaffold(body: Text('sign up')),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the first time starts with the slides, later with Log In', () async {
    expect(await signedOutStart(), isA<OnboardingScreen>());
    await WelcomeSeen.mark();
    expect(await signedOutStart(), isA<LoginScreen>());
  });

  testWidgets('Skip opens Create Account and remembers it', (t) async {
    await t.pumpWidget(_host(_slides()));
    await t.tap(find.byKey(const Key('onboard-skip')));
    await t.pumpAndSettle();
    expect(find.text('sign up'), findsOneWidget);
    expect(await WelcomeSeen.read(), isTrue);
  });

  testWidgets('Next walks the four slides, then Get Started', (t) async {
    await t.pumpWidget(_host(_slides()));
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('onboard-next')).hitTestable());
      await t.pumpAndSettle();
    }
    expect(find.text('Get Started'), findsOneWidget);
    await t.tap(find.byKey(const Key('onboard-next')).hitTestable());
    await t.pumpAndSettle();
    expect(find.text('sign up'), findsOneWidget);
  });

  testWidgets('splash sends a signed-out person on after a moment', (t) async {
    await t.pumpWidget(
      _host(
        SplashScreen(
          authChanges: Stream<User?>.value(null),
          signedOutPage: () async => const Scaffold(body: Text('next page')),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('next page'), findsOneWidget);
  });

  for (final lang in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(390, 844), 1.0),
      (const Size(768, 1024), 1.0),
      (const Size(320, 568), 1.6),
    ]) {
      testWidgets('layout $lang ${size.width.toInt()} x$scale', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final l10n = await AppLocalizations.delegate.load(Locale(lang));

        await t.pumpWidget(_host(_slides(), lang));
        await t.pumpAndSettle();
        expect(find.text(l10n.onboardTitle1), findsOneWidget);
        expect(t.takeException(), isNull);

        await t.pumpWidget(
          _host(
            SplashScreen(key: UniqueKey(), authChanges: const Stream.empty()),
            lang,
          ),
        );
        await t.pump();
        expect(find.text(l10n.splashTagline), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
