import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_gate.dart';
import 'package:med_remind_app/features/onboarding/app_blocked_screen.dart';
import 'package:med_remind_app/features/onboarding/legal_reconsent_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

Widget app(
  Widget home, {
  Locale locale = const Locale('en'),
  double text = 1,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
    child: child!,
  ),
  home: home,
);

LegalReconsentScreen consent(Future<void> Function(String) accept) =>
    LegalReconsentScreen(
      uid: 'u1',
      accept: accept,
      next: (_) => const Scaffold(body: Text('dashboard')),
    );

Future<void> agreeAndAccept(WidgetTester t, AppLocalizations l10n) async {
  await t.ensureVisible(find.byType(Checkbox));
  await t.tap(find.byType(Checkbox));
  await t.pump();
  await t.ensureVisible(find.text(l10n.legalReconsentAccept));
  await t.tap(find.text(l10n.legalReconsentAccept));
  await t.pump();
}

void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('offline acceptance does not hold the person', (t) async {
    await t.pumpWidget(app(consent((_) => Completer<void>().future)));
    await agreeAndAccept(t, l10n);
    await t.pump(const Duration(seconds: 11));
    await t.pumpAndSettle();
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('a refused save stays and says so', (t) async {
    await t.pumpWidget(app(consent((_) async => throw Exception('denied'))));
    await agreeAndAccept(t, l10n);
    await t.pumpAndSettle();
    expect(find.text('dashboard'), findsNothing);
    expect(find.text(l10n.legalReconsentError), findsOneWidget);
  });

  testWidgets('a store that does not open is reported', (t) async {
    await t.pumpWidget(
      app(
        AppBlockedScreen(
          status: AppGateStatus.updateRequired,
          openStore: () async => false,
        ),
      ),
    );
    await t.tap(find.text(l10n.appBlockedUpdateButton));
    await t.pumpAndSettle();
    expect(find.text(l10n.appBlockedStoreError), findsOneWidget);
  });

  for (final status in [
    AppGateStatus.maintenance,
    AppGateStatus.updateRequired,
  ]) {
    testWidgets('$status: Try again answers when still blocked', (t) async {
      await t.pumpWidget(
        app(AppBlockedScreen(status: status, recheck: () async => status)),
      );
      await t.tap(find.text(l10n.appBlockedRetryButton));
      await t.pumpAndSettle();
      expect(find.text(l10n.appBlockedStillBlocked), findsOneWidget);
    });
  }

  for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (768.0, 1.0),
      (320.0, 2.0),
    ]) {
      testWidgets('$code $width x$scale: no overflow', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 640);
        addTearDown(t.view.reset);
        for (final screen in <Widget>[
          const AppBlockedScreen(status: AppGateStatus.updateRequired),
          const AppBlockedScreen(status: AppGateStatus.maintenance),
          consent((_) async {}),
        ]) {
          await t.pumpWidget(app(screen, locale: Locale(code), text: scale));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
      });
    }
  }
}
