import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/profile/notification_setup_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

int went = 0;
int asked = 0;

Future<void> open(
  WidgetTester t, {
  Future<bool> Function()? request,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1000),
}) async {
  went = 0;
  asked = 0;
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NotificationSetupScreen(
        key: UniqueKey(),
        requestPermission: () async {
          asked++;
          return request == null ? true : await request();
        },
        onContinue: () => went++,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  testWidgets('says only what the app really does', (t) async {
    await open(t);
    expect(find.textContaining('Dose reminders'), findsOneWidget);
    // There is no refill notification (low stock shows inside the app only).
    expect(find.textContaining('Refill'), findsNothing);
    expect(find.textContaining('doctor appointments'), findsOneWidget);
    // These were promised before but are not done by this app.
    expect(find.textContaining('Caregiver alerts'), findsNothing);
    expect(find.textContaining('10 min'), findsNothing);
  });

  testWidgets('allowed: asks once and goes on', (t) async {
    await open(t);
    await t.tap(find.text('Allow Notifications'));
    await t.pumpAndSettle();
    expect(asked, 1);
    expect(went, 1);
  });

  testWidgets('refused: stays, says reminders will not sound, then continues', (
    t,
  ) async {
    await open(t, request: () async => false);
    await t.tap(find.text('Allow Notifications'));
    await t.pumpAndSettle();
    expect(went, 0);
    expect(f('ns-notice'), findsOneWidget);
    expect(find.textContaining('reminders will not sound'), findsOneWidget);
    expect(find.text('Allow Notifications'), findsNothing);
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(went, 1);
  });

  testWidgets(
    'a failed request says so plainly (no raw error) and allows retry',
    (t) async {
      var fail = true;
      await open(
        t,
        request: () async {
          if (fail) throw StateError('boom');
          return true;
        },
      );
      await t.tap(find.text('Allow Notifications'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not ask'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(went, 0);
      fail = false;
      await t.tap(find.text('Allow Notifications'));
      await t.pumpAndSettle();
      expect(went, 1);
    },
  );

  testWidgets('Not now and Skip go on without asking', (t) async {
    await open(t);
    await t.tap(f('ns-not-now'));
    await t.pumpAndSettle();
    await t.tap(f('onboarding-skip'));
    await t.pumpAndSettle();
    expect(went, 2);
    expect(asked, 0);
    expect(t.getSize(f('ns-not-now')).height, greaterThanOrEqualTo(44));
  });

  testWidgets('a second tap while asking does not ask twice', (t) async {
    await open(
      t,
      request: () =>
          Future<bool>.delayed(const Duration(seconds: 1), () => true),
    );
    await t.tap(find.text('Allow Notifications'));
    await t.pump();
    await t.tap(find.text('Allow Notifications'), warnIfMissed: false);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(asked, 1);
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
          await t.tap(find.byType(ElevatedButton).first);
          await t.pumpAndSettle();
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, screen: const Size(320, 800));
      expect(t.takeException(), isNull);
    });

    testWidgets('the refusal text fits at 320 in French', (t) async {
      await open(
        t,
        request: () async => false,
        locale: const Locale('fr'),
        screen: const Size(320, 800),
      );
      await t.tap(find.byType(ElevatedButton).first);
      await t.pumpAndSettle();
      expect(f('ns-notice'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
