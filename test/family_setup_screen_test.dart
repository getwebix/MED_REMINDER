import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/profile/family_setup_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

int finished = 0, invited = 0, joined = 0;

Future<void> open(
  WidgetTester t, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 900),
}) async {
  finished = invited = joined = 0;
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FamilySetupScreen(
        onFinish: () => finished++,
        openInvite: () => invited++,
        openJoin: () => joined++,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  testWidgets('promises nothing it does not do: no "Invite sent", no input', (
    t,
  ) async {
    await open(t);
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('Invite sent'), findsNothing);
    expect(find.text('Send Invite'), findsNothing);
    expect(find.textContaining('code'), findsWidgets);
  });

  testWidgets('the two choices open the real screens', (t) async {
    await open(t);
    await t.ensureVisible(f('fs-invite'));
    await t.tap(f('fs-invite'));
    await t.ensureVisible(f('fs-join'));
    await t.pumpAndSettle();
    await t.tap(f('fs-join'));
    expect(invited, 1);
    expect(joined, 1);
    expect(finished, 0);
  });

  testWidgets('Finish and Skip both end the setup', (t) async {
    await open(t);
    await t.tap(find.text('Finish setup'));
    await t.tap(f('onboarding-skip'));
    expect(finished, 2);
  });

  testWidgets('choices are big and the step line is translated', (t) async {
    await open(t, locale: const Locale('fr'));
    expect(find.text('Étape 3 sur 3'), findsOneWidget);
    expect(t.getSize(f('fs-invite')).height, greaterThanOrEqualTo(64));
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            locale: Locale(code),
            screen: Size(w, w < 400 ? 800 : 1024),
          );
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, screen: const Size(320, 800));
      expect(t.takeException(), isNull);
    });
  });
}
