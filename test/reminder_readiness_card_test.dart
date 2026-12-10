import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:med_remind_app/core/reminders/reminder_readiness.dart';
import 'package:med_remind_app/features/settings/reminder_readiness_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

Widget app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

ReminderReadiness r({
  bool n = true,
  bool e = true,
  bool b = true,
  String maker = 'google',
}) => ReminderReadiness(
  notifications: n,
  exactAlarms: e,
  batteryUnrestricted: b,
  manufacturer: maker,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ReminderReadinessCardState.resetPrompt();
  });

  testWidgets('all allowed: the card shows nothing', (t) async {
    await t.pumpWidget(app(ReminderReadinessCard(service: () async => r())));
    await t.pump();
    expect(find.byKey(const Key('reminder-readiness-card')), findsNothing);
  });

  testWidgets('notifications off: the card shows and opens the sheet', (
    t,
  ) async {
    await t.pumpWidget(
      app(ReminderReadinessCard(service: () async => r(n: false))),
    );
    await t.pump();
    expect(find.byKey(const Key('reminder-readiness-card')), findsOneWidget);
    await t.tap(find.byKey(const Key('reminder-readiness-fix')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('reminder-setup-sheet')), findsOneWidget);
    expect(
      find.byKey(const Key('reminder-allow-notifications')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reminder-step-exactAlarms')), findsOneWidget);
  });

  testWidgets('autoPrompt opens the sheet once by itself', (t) async {
    await t.pumpWidget(
      app(
        ReminderReadinessCard(
          autoPrompt: true,
          service: () async => r(e: false),
        ),
      ),
    );
    await t.pump();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('reminder-setup-sheet')), findsOneWidget);
  });

  testWidgets('autoPrompt does not open again for the same missing step', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      'reminder_setup_prompted_v1': 'fullScreen',
    });
    await t.pumpWidget(
      app(
        ReminderReadinessCard(
          autoPrompt: true,
          service: () async => ReminderReadiness(
            notifications: true,
            exactAlarms: true,
            batteryUnrestricted: true,
            manufacturer: 'xiaomi',
            autostartShown: true,
            lockScreenShown: true,
            fullScreen: false,
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('reminder-setup-sheet')), findsNothing);
    // The card on Home still offers it.
    expect(find.byKey(const Key('reminder-readiness-card')), findsOneWidget);
  });

  testWidgets('the sheet runs the tapped step and then re-checks', (t) async {
    var granted = false;
    final ran = <ReminderStep>[];
    await t.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => ReminderSetupSheet(
                check: () async => r(e: granted),
                run: (s) async {
                  ran.add(s);
                  granted = true;
                },
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const Key('reminder-allow-exactAlarms')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(ran, [ReminderStep.exactAlarms]);
    expect(find.byKey(const Key('reminder-allow-exactAlarms')), findsNothing);
    expect(find.byKey(const Key('reminder-setup-done')), findsOneWidget);
  });

  testWidgets('Xiaomi sees the autostart step in the sheet', (t) async {
    await t.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => ReminderSetupSheet(
                check: () async => r(maker: 'xiaomi'),
                run: (_) async {},
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('reminder-step-autostart')), findsOneWidget);
  });

  testWidgets('Xiaomi can open its lock screen page from the sheet', (t) async {
    final opened = <ReminderStep>[];
    await t.pumpWidget(
      app(
        ReminderSetupSheet(
          check: () async => r(maker: 'xiaomi'),
          run: (step) async => opened.add(step),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-lockScreen')), findsOneWidget);
    await t.tap(find.byKey(const Key('reminder-allow-lockScreen')));
    await t.pumpAndSettle();
    expect(opened, [ReminderStep.lockScreen]);
  });

  testWidgets('a Pixel is not asked about the Xiaomi page', (t) async {
    await t.pumpWidget(
      app(ReminderSetupSheet(check: () async => r(), run: (_) async {})),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('reminder-step-lockScreen')), findsNothing);
  });
}
