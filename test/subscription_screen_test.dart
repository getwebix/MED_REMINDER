import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:med_remind_app/core/subscription/subscription_repository.dart';
import 'package:med_remind_app/core/subscription/subscription_service.dart';
import 'package:med_remind_app/features/settings/subscription_screen.dart';
import 'package:med_remind_app/features/settings/subscription_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeSource implements SubscriptionSource {
  FakeSource({this.info, this.userId = 'u1'});

  SubscriptionInfo? info;
  Object? loadError;
  Object? restoreError;
  Object? storeError;
  String? userId;
  Completer<void>? loadGate;
  int loads = 0;
  int restores = 0;
  int storeOpens = 0;

  /// What a restore brings (null = nothing changes).
  SubscriptionInfo? afterRestore;

  @override
  String? get uid => userId;

  @override
  Future<SubscriptionInfo?> load(String uid) async {
    loads++;
    if (loadGate != null) await loadGate!.future;
    if (loadError != null) throw loadError!;
    return info;
  }

  @override
  Future<void> restore(String uid) async {
    restores++;
    if (restoreError != null) throw restoreError!;
    if (afterRestore != null) info = afterRestore;
  }

  @override
  Future<void> openStore(String uid) async {
    storeOpens++;
    if (storeError != null) throw storeError!;
  }
}

final soon = DateTime.now().add(const Duration(days: 30));
final past = DateTime.now().subtract(const Duration(days: 30));

SubscriptionInfo sub(
  SubscriptionPlan plan,
  SubscriptionStatus status, {
  DateTime? ends,
  bool renews = false,
}) => SubscriptionInfo(
  uid: 'u1',
  plan: plan,
  status: status,
  expiresAt: ends,
  renewalEnabled: renews,
);

Future<FakeSource> open(
  WidgetTester t, {
  FakeSource? source,
  String language = 'en',
  double w = 390,
  double h = 1400,
}) async {
  final src = source ?? FakeSource();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SubscriptionScreen(source: src),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return src;
}

String textOf(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  group('the plan it shows', () {
    testWidgets('no subscription: the free plan, no Pro things', (t) async {
      await open(t);
      expect(textOf(t, 'subscription-plan'), 'Free');
      expect(textOf(t, 'subscription-status'), 'No active subscription');
      expect(find.byKey(const Key('subscription-date')), findsNothing);
      expect(find.byKey(const Key('subscription-pro-badge')), findsNothing);
      expect(find.byKey(const Key('subscription-manage')), findsNothing);
      expect(find.byKey(const Key('subscription-restore')), findsOneWidget);
    });

    testWidgets('Pro monthly that renews', (t) async {
      final src = FakeSource(
        info: sub(
          SubscriptionPlan.monthlyPremium,
          SubscriptionStatus.active,
          ends: soon,
          renews: true,
        ),
      );
      await open(t, source: src);
      expect(textOf(t, 'subscription-plan'), 'Solo Pro · Monthly');
      expect(textOf(t, 'subscription-status'), 'Active');
      expect(find.text('Renews on'), findsOneWidget);
      expect(
        textOf(t, 'subscription-date'),
        DateFormat.yMMMd('en').format(soon),
      );
      expect(find.byKey(const Key('subscription-pro-badge')), findsOneWidget);
      expect(find.byKey(const Key('subscription-manage')), findsOneWidget);
    });

    testWidgets('Pro annual', (t) async {
      await open(
        t,
        source: FakeSource(
          info: sub(
            SubscriptionPlan.annualPremium,
            SubscriptionStatus.active,
            ends: soon,
            renews: true,
          ),
        ),
      );
      expect(textOf(t, 'subscription-plan'), 'Solo Pro · Annual');
    });

    testWidgets('Family', (t) async {
      await open(
        t,
        source: FakeSource(
          info: sub(
            SubscriptionPlan.familyPlan,
            SubscriptionStatus.active,
            ends: soon,
            renews: true,
          ),
        ),
      );
      expect(textOf(t, 'subscription-plan'), 'Family Pro');
    });

    testWidgets('cancelled but paid: still Pro, "Access until"', (t) async {
      await open(
        t,
        source: FakeSource(
          info: sub(
            SubscriptionPlan.monthlyPremium,
            SubscriptionStatus.canceled,
            ends: soon,
          ),
        ),
      );
      expect(textOf(t, 'subscription-status'), startsWith('Cancelled'));
      expect(find.text('Access until'), findsOneWidget);
      expect(find.text('Renews on'), findsNothing);
      expect(find.byKey(const Key('subscription-pro-badge')), findsOneWidget);
    });

    testWidgets('free trial', (t) async {
      await open(
        t,
        source: FakeSource(
          info: sub(
            SubscriptionPlan.monthlyPremium,
            SubscriptionStatus.trial,
            ends: soon,
          ),
        ),
      );
      expect(textOf(t, 'subscription-status'), 'Free trial');
      expect(find.byKey(const Key('subscription-pro-badge')), findsOneWidget);
    });

    testWidgets('expired: no Pro, "Expired on"', (t) async {
      await open(
        t,
        source: FakeSource(
          info: sub(
            SubscriptionPlan.monthlyPremium,
            SubscriptionStatus.expired,
            ends: past,
          ),
        ),
      );
      expect(textOf(t, 'subscription-status'), 'Expired');
      expect(find.text('Expired on'), findsOneWidget);
      expect(find.byKey(const Key('subscription-pro-badge')), findsNothing);
      expect(find.byKey(const Key('subscription-manage')), findsNothing);
    });

    testWidgets('nothing is invented: no price, no "Solo Pro" for Free', (
      t,
    ) async {
      await open(t);
      expect(find.textContaining(r'$'), findsNothing);
      expect(find.textContaining('Solo Pro'), findsNothing);
      expect(find.textContaining('coming soon'), findsNothing);
    });

    testWidgets('nobody signed in: free plan, no restore or manage', (t) async {
      final src = await open(t, source: FakeSource(userId: null));
      expect(src.loads, 0);
      expect(textOf(t, 'subscription-plan'), 'Free');
      expect(find.byKey(const Key('subscription-restore')), findsNothing);
      expect(find.byKey(const Key('subscription-manage')), findsNothing);
    });
  });

  group('loading and failing', () {
    testWidgets('while loading: a skeleton, not a spinner or a plan', (
      t,
    ) async {
      final src = FakeSource()..loadGate = Completer<void>();
      await open(t, source: src);
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('subscription-plan')), findsNothing);
      src.loadGate!.complete();
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('subscription-plan')), findsOneWidget);
    });

    testWidgets('a failed read says so and never shows the free plan', (
      t,
    ) async {
      final src = FakeSource()..loadError = Exception('offline');
      await open(t, source: src);
      expect(find.byKey(const Key('subscription-retry')), findsOneWidget);
      expect(find.byKey(const Key('subscription-plan')), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
    });

    testWidgets('Try again reads again and then shows the plan', (t) async {
      final src = FakeSource(
        info: sub(
          SubscriptionPlan.monthlyPremium,
          SubscriptionStatus.active,
          ends: soon,
          renews: true,
        ),
      )..loadError = Exception('offline');
      await open(t, source: src);
      src.loadError = null;
      await t.tap(find.byKey(const Key('subscription-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.loads, 2);
      expect(textOf(t, 'subscription-plan'), 'Solo Pro · Monthly');
    });
  });

  group('restore purchases', () {
    testWidgets('finds a Pro plan: says restored and shows it', (t) async {
      final src = FakeSource()
        ..afterRestore = sub(
          SubscriptionPlan.monthlyPremium,
          SubscriptionStatus.active,
          ends: soon,
          renews: true,
        );
      await open(t, source: src);
      await t.tap(find.byKey(const Key('subscription-restore')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Purchases restored'), findsOneWidget);
      expect(textOf(t, 'subscription-plan'), 'Solo Pro · Monthly');
    });

    testWidgets('finds nothing: says so (no false "restored")', (t) async {
      final src = await open(t);
      await t.tap(find.byKey(const Key('subscription-restore')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.restores, 1);
      expect(find.text('No earlier purchases were found.'), findsOneWidget);
      expect(find.text('Purchases restored'), findsNothing);
    });

    testWidgets('purchases not set up: a localized message', (t) async {
      final src = FakeSource()
        ..restoreError = const SubscriptionUnavailableException();
      await open(t, source: src, language: 'fr');
      await t.tap(find.byKey(const Key('subscription-restore')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(
        find.text('Les achats ne sont pas disponibles pour le moment.'),
        findsOneWidget,
      );
      expect(find.textContaining('Purchases are not available'), findsNothing);
    });

    testWidgets('another failure: a localized message, no raw error', (
      t,
    ) async {
      final src = FakeSource()..restoreError = Exception('raw boom');
      await open(t, source: src);
      await t.tap(find.byKey(const Key('subscription-restore')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(
        find.text('Could not restore purchases. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
    });
  });

  group('manage or cancel in the store', () {
    FakeSource pro() => FakeSource(
      info: sub(
        SubscriptionPlan.monthlyPremium,
        SubscriptionStatus.active,
        ends: soon,
        renews: true,
      ),
    );

    testWidgets('Not now: the store is not opened', (t) async {
      final src = await open(t, source: pro());
      await t.tap(find.byKey(const Key('subscription-manage')));
      await t.pumpAndSettle();
      expect(find.text('Manage your subscription?'), findsOneWidget);
      await t.tap(find.byKey(const Key('subscription-manage-cancel')));
      await t.pumpAndSettle();
      expect(src.storeOpens, 0);
    });

    testWidgets('Open the store: it is opened', (t) async {
      final src = await open(t, source: pro());
      await t.tap(find.byKey(const Key('subscription-manage')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('subscription-manage-open')));
      await t.pumpAndSettle();
      expect(src.storeOpens, 1);
    });

    testWidgets('the store cannot be opened: a localized message', (t) async {
      final src = pro()..storeError = Exception('no browser: raw');
      await open(t, source: src);
      await t.tap(find.byKey(const Key('subscription-manage')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('subscription-manage-open')));
      await t.pumpAndSettle();
      expect(
        find.text('Could not open the store. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('raw'), findsNothing);
    });
  });

  group('5 languages, all sizes', () {
    const english = [
      'Subscription',
      'Free',
      'Active',
      'Access until',
      'Restore purchases',
      'Manage or cancel in the store',
      'Compare all features & plans',
      'PRO',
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
            source: FakeSource(
              info: sub(
                SubscriptionPlan.annualPremium,
                SubscriptionStatus.canceled,
                ends: soon,
              ),
            ),
          );
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -2000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final word in english) {
              // "PRO" is the same word in Spanish and French.
              if (word == 'PRO' && (code == 'es' || code == 'fr')) continue;
              expect(find.text(word), findsNothing, reason: word);
            }
          }
        });
      }
    }
  });
}
