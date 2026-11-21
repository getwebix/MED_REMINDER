import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/settings/compare_plans_screen.dart';
import 'package:med_remind_app/features/settings/payment_success_screen.dart';
import 'package:med_remind_app/features/settings/upgrade_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

Future<void> show(
  WidgetTester t,
  Widget screen, {
  String language = 'en',
  double w = 390,
  double h = 1400,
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

void main() {
  group('Payment success', () {
    testWidgets('greets the real name and the plan that was bought', (t) async {
      await show(
        t,
        const PaymentSuccessScreen(planId: 'family', name: 'Amina Khan'),
      );
      expect(
        t.widget<Text>(find.byKey(const Key('payment-welcome'))).data,
        'Welcome to Family Pro, Amina Khan. All Pro features are unlocked.',
      );
    });

    testWidgets('Solo is named Solo Pro', (t) async {
      await show(t, const PaymentSuccessScreen(planId: 'solo', name: 'A'));
      expect(find.textContaining('Welcome to Solo Pro'), findsOneWidget);
    });

    testWidgets('no made-up order, receipt, card or date', (t) async {
      await show(t, const PaymentSuccessScreen(planId: 'solo', name: 'A'));
      for (final text in [
        'Order',
        'MRN-',
        'Apple Pay',
        'Receipt',
        '@email.com',
        'Next billing',
        'Trial',
        'PDF •',
        'Sarah',
        'coming soon',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
    });

    testWidgets('the button goes back to the app', (t) async {
      var went = false;
      await show(
        t,
        PaymentSuccessScreen(
          planId: 'solo',
          name: 'A',
          onStart: () => went = true,
        ),
      );
      await t.tap(find.byKey(const Key('payment-start')));
      expect(went, isTrue);
    });
  });

  group('Compare plans', () {
    testWidgets('no made-up quote, guarantee, badges or prices', (t) async {
      await show(t, const ComparePlansScreen());
      for (final text in [
        'Sarah',
        'Subscriber',
        'Money Back',
        'Guarantee',
        'HIPAA',
        '256-bit',
        'Encrypted',
        'Most Loved',
        'Save 40',
        r'$',
        'coming soon',
        'up to 5',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
    });

    testWidgets('lists the features and the three plans', (t) async {
      await show(t, const ComparePlansScreen());
      expect(find.text('Free'), findsWidgets);
      expect(find.text('Solo'), findsWidgets);
      expect(find.text('Family'), findsWidgets);
      expect(find.text('Interaction & allergy checks'), findsOneWidget);
    });

    testWidgets('Choose Solo opens Upgrade on Solo', (t) async {
      await show(t, const ComparePlansScreen());
      await t.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
      await t.pump();
      await t.tap(find.text('Choose Solo Pro'));
      await t.pumpAndSettle();
      expect(find.byType(UpgradeScreen), findsOneWidget);
    });

    testWidgets('Continue with Free just goes back', (t) async {
      await show(t, const ComparePlansScreen());
      await t.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
      await t.pump();
      await t.tap(find.text('Continue with Free basic plan'));
      await t.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        final name = '$code ${size.width.toInt()}x${size.height.toInt()}';

        testWidgets('payment success $name', (t) async {
          await show(
            t,
            const PaymentSuccessScreen(planId: 'family', name: 'Amina Khan'),
            language: code,
            w: size.width,
            h: size.height,
          );
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Payment Successful'), findsNothing);
            expect(find.text('Start Using Pro'), findsNothing);
          }
        });

        testWidgets('compare plans $name', (t) async {
          await show(
            t,
            const ComparePlansScreen(),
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
            expect(find.text('Compare Plans'), findsNothing);
            expect(find.text('Choose Solo Pro'), findsNothing);
          }
        });
      }
    }
  });
}
