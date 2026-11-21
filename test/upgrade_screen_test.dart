import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/subscription/subscription_repository.dart';
import 'package:med_remind_app/core/subscription/subscription_service.dart';
import 'package:med_remind_app/features/settings/compare_plans_screen.dart';
import 'package:med_remind_app/features/settings/payment_success_screen.dart';
import 'package:med_remind_app/features/settings/upgrade_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

Future<void> open(
  WidgetTester t, {
  String? uid,
  Future<void> Function(String, SubscriptionPlan)? subscribe,
  Future<SubscriptionInfo?> Function(String)? restore,
  Map<SubscriptionPlan, String> prices = const {},
  String? plan,
  String language = 'en',
  double w = 450,
  double h = 1600,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: UpgradeScreen(
        initialPlanId: plan,
        uidProvider: () => uid,
        onSubscribe: subscribe ?? (_, _) async {},
        onRestore: restore ?? (_) async => null,
        loadPrices: () async => prices,
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

Future<void> tapKey(WidgetTester t, String key) async {
  final finder = find.byKey(Key(key));
  await t.ensureVisible(finder);
  await t.pump();
  await t.tap(finder);
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  group('what it says', () {
    testWidgets('title, plans, toggle, subscribe and restore', (t) async {
      await open(t);
      expect(find.text('Upgrade'), findsOneWidget);
      expect(find.text('Solo Pro'), findsOneWidget);
      expect(find.text('Family Pro'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Annual'), findsOneWidget);
      expect(find.byKey(const Key('upgrade-subscribe')), findsOneWidget);
      expect(find.byKey(const Key('upgrade-restore')), findsOneWidget);
    });

    testWidgets('nothing is promised that the store decides', (t) async {
      await open(t);
      expect(find.textContaining('Free Trial'), findsNothing);
      expect(find.textContaining('7-Day'), findsNothing);
      expect(find.textContaining('Nothing due'), findsNothing);
      expect(find.textContaining('Save '), findsNothing);
      expect(find.textContaining('was '), findsNothing);
      expect(find.textContaining('Popular'), findsNothing);
      expect(find.textContaining('Sarah'), findsNothing);
      expect(find.textContaining('up to 5'), findsNothing);
      expect(find.byKey(const Key('upgrade-price-note')), findsOneWidget);
    });

    testWidgets('no store price: no price is shown', (t) async {
      await open(t);
      expect(find.byKey(const Key('upgrade-price-solo')), findsNothing);
      expect(find.byKey(const Key('upgrade-price-family')), findsNothing);
      expect(find.textContaining(r'$'), findsNothing);
    });

    testWidgets('the store price is shown with its period', (t) async {
      await open(
        t,
        prices: {
          SubscriptionPlan.annualPremium: '39,99 €',
          SubscriptionPlan.monthlyPremium: '4,99 €',
          SubscriptionPlan.familyPlan: '79,99 €',
        },
      );
      expect(
        t.widget<Text>(find.byKey(const Key('upgrade-price-solo'))).data,
        '39,99 €/yr',
      );
      expect(
        t.widget<Text>(find.byKey(const Key('upgrade-price-family'))).data,
        '79,99 €',
      );
      await t.tap(find.byKey(const Key('upgrade-monthly')));
      await t.pump();
      expect(
        t.widget<Text>(find.byKey(const Key('upgrade-price-solo'))).data,
        '4,99 €/mo',
      );
    });

    testWidgets('a price the store did not give is not shown', (t) async {
      await open(t, prices: {SubscriptionPlan.monthlyPremium: '4,99 €'});
      // Annual is selected but the store gave no annual price.
      expect(find.byKey(const Key('upgrade-price-solo')), findsNothing);
      await t.tap(find.byKey(const Key('upgrade-monthly')));
      await t.pump();
      expect(find.byKey(const Key('upgrade-price-solo')), findsOneWidget);
    });
  });

  group('buying the plan that is on screen', () {
    Future<SubscriptionPlan?> buy(
      WidgetTester t, {
      String? plan,
      bool monthly = false,
    }) async {
      SubscriptionPlan? bought;
      await open(
        t,
        uid: 'u1',
        plan: plan,
        subscribe: (_, p) async => bought = p,
      );
      if (monthly) {
        await t.tap(find.byKey(const Key('upgrade-monthly')));
        await t.pump();
      }
      await tapKey(t, 'upgrade-subscribe');
      return bought;
    }

    testWidgets('Solo + Annual buys the annual plan', (t) async {
      expect(await buy(t), SubscriptionPlan.annualPremium);
    });

    testWidgets('Solo + Monthly buys the monthly plan', (t) async {
      expect(await buy(t, monthly: true), SubscriptionPlan.monthlyPremium);
    });

    testWidgets('Family buys the family plan', (t) async {
      expect(await buy(t, plan: 'family'), SubscriptionPlan.familyPlan);
    });

    testWidgets('choosing Family on screen buys Family', (t) async {
      SubscriptionPlan? bought;
      await open(t, uid: 'u1', subscribe: (_, p) async => bought = p);
      await t.tap(find.byKey(const Key('upgrade-plan-family')));
      await t.pump();
      await tapKey(t, 'upgrade-subscribe');
      expect(bought, SubscriptionPlan.familyPlan);
    });

    testWidgets('an unknown starting plan falls back to Solo', (t) async {
      expect(await buy(t, plan: 'nonsense'), SubscriptionPlan.annualPremium);
    });

    testWidgets('after a purchase the success page opens', (t) async {
      await open(t, uid: 'u1');
      await tapKey(t, 'upgrade-subscribe');
      await t.pumpAndSettle();
      expect(find.byType(PaymentSuccessScreen), findsOneWidget);
    });
  });

  group('when it does not work out', () {
    testWidgets('signed out: asks to sign in, buys nothing', (t) async {
      var bought = false;
      await open(t, uid: null, subscribe: (_, _) async => bought = true);
      await tapKey(t, 'upgrade-subscribe');
      expect(find.text('Please sign in first.'), findsOneWidget);
      expect(bought, isFalse);
    });

    testWidgets('a failure: a localized message, no raw error', (t) async {
      await open(
        t,
        uid: 'u1',
        language: 'es',
        subscribe: (_, _) async => throw Exception('store down: raw'),
      );
      await tapKey(t, 'upgrade-subscribe');
      expect(
        find.text('No se pudo completar la compra. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.textContaining('raw'), findsNothing);
      expect(find.byType(PaymentSuccessScreen), findsNothing);
    });

    testWidgets('closing the store sheet says nothing', (t) async {
      await open(
        t,
        uid: 'u1',
        subscribe: (_, _) async => throw const PurchaseCancelledException(),
      );
      await tapKey(t, 'upgrade-subscribe');
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(PaymentSuccessScreen), findsNothing);
    });

    testWidgets('a plan the store does not offer is said so', (t) async {
      await open(
        t,
        uid: 'u1',
        subscribe: (_, _) async => throw const PlanNotOfferedException(),
      );
      await tapKey(t, 'upgrade-subscribe');
      expect(
        find.text('This plan is not available right now.'),
        findsOneWidget,
      );
    });

    testWidgets('purchases not set up: its own message', (t) async {
      await open(
        t,
        uid: 'u1',
        subscribe: (_, _) async =>
            throw const SubscriptionUnavailableException(),
      );
      await tapKey(t, 'upgrade-subscribe');
      expect(
        find.text('Purchases are not available right now.'),
        findsOneWidget,
      );
    });

    testWidgets('a second tap while buying buys once', (t) async {
      final gate = Completer<void>();
      var calls = 0;
      await open(
        t,
        uid: 'u1',
        subscribe: (_, _) async {
          calls++;
          await gate.future;
        },
      );
      await tapKey(t, 'upgrade-subscribe');
      await t.tap(find.byKey(const Key('upgrade-subscribe')));
      await t.pump();
      expect(calls, 1);
      gate.complete();
      await t.pumpAndSettle();
    });
  });

  group('restore', () {
    testWidgets('signed out: says sign in, calls nothing', (t) async {
      var called = false;
      await open(
        t,
        uid: null,
        restore: (_) async {
          called = true;
          return null;
        },
      );
      await tapKey(t, 'upgrade-restore');
      expect(find.text('Please sign in first.'), findsOneWidget);
      expect(called, isFalse);
    });

    testWidgets('nothing to restore: says so', (t) async {
      await open(t, uid: 'u1', restore: (_) async => null);
      await tapKey(t, 'upgrade-restore');
      expect(find.text('No earlier purchases were found.'), findsOneWidget);
    });

    testWidgets('a Pro plan found: restored', (t) async {
      await open(
        t,
        uid: 'u1',
        restore: (_) async => SubscriptionInfo(
          uid: 'u1',
          plan: SubscriptionPlan.monthlyPremium,
          status: SubscriptionStatus.active,
          expiresAt: DateTime.now().add(const Duration(days: 20)),
        ),
      );
      await tapKey(t, 'upgrade-restore');
      expect(find.text('Purchases restored'), findsOneWidget);
    });

    testWidgets('an error: localized, no raw text', (t) async {
      await open(
        t,
        uid: 'u1',
        language: 'fr',
        restore: (_) async => throw Exception('boom raw'),
      );
      await tapKey(t, 'upgrade-restore');
      expect(
        find.text('Impossible de restaurer les achats. Réessayez.'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
    });
  });

  testWidgets('the comparison link opens Compare plans', (t) async {
    await open(t);
    await tapKey(t, 'upgrade-compare');
    await t.pumpAndSettle();
    expect(find.byType(ComparePlansScreen), findsOneWidget);
  });

  group('5 languages, all sizes', () {
    const english = [
      'Upgrade',
      'Monthly',
      'Annual',
      'Subscribe',
      'Restore Purchase',
      'Choose your plan',
      'Compare all features & plans',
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
            language: code,
            w: size.width,
            h: size.height,
            prices: {
              SubscriptionPlan.annualPremium: '39,99 €',
              SubscriptionPlan.familyPlan: '79,99 €',
            },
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
