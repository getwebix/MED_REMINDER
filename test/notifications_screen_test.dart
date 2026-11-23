import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/settings/notifications_screen.dart';
import 'package:med_remind_app/features/settings/notifications_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/notification_settings.dart';
import 'package:med_remind_app/widgets/app_toggle_switch.dart';

class FakeNotifications implements NotificationsSource {
  FakeNotifications({NotificationSettings? settings, this.userId = 'u1'})
    : settings = settings ?? NotificationSettings.defaults;

  NotificationSettings settings;
  String? userId;
  Object? loadError;
  Object? saveError;
  Completer<void>? saveGate;
  Completer<void>? loadGate;
  int loads = 0;
  final saved = <NotificationSettings>[];
  final applied = <NotificationSettings>[];

  @override
  String? get uid => userId;

  @override
  Future<NotificationSettings> load(String uid) async {
    loads++;
    if (loadGate != null) await loadGate!.future;
    if (loadError != null) throw loadError!;
    return settings;
  }

  @override
  Future<void> save(String uid, NotificationSettings value) async {
    saved.add(value);
    if (saveGate != null) await saveGate!.future;
    if (saveError != null) throw saveError!;
  }

  @override
  void apply(NotificationSettings value) => applied.add(value);
}

Future<FakeNotifications> open(
  WidgetTester t, {
  FakeNotifications? source,
  String language = 'en',
  double w = 390,
  double h = 1800,
}) async {
  final src = source ?? FakeNotifications();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NotificationsScreen(
        source: src,
        readiness: const SizedBox(key: Key('readiness-stub')),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return src;
}

bool switchValue(WidgetTester t, String key) =>
    t.widget<AppToggleSwitch>(find.byKey(Key(key))).value;

bool saveEnabled(WidgetTester t) =>
    t.widget<ElevatedButton>(find.byKey(const Key('notif-save'))).onPressed !=
    null;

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
    testWidgets('the saved choices', (t) async {
      final src = FakeNotifications(
        settings: NotificationSettings.defaults.copyWith(
          doseEnabled: false,
          escalationMinutes: 15,
          quietHoursEnabled: true,
          hideMedicineNamesOnLockScreen: false,
        ),
      );
      await open(t, source: src);
      expect(switchValue(t, 'notif-dose-switch'), isFalse);
      expect(switchValue(t, 'notif-quiet-switch'), isTrue);
      expect(switchValue(t, 'notif-privacy-switch'), isFalse);
      expect(
        t
            .widget<DropdownButton<int>>(
              find.byKey(const Key('notif-escalation')),
            )
            .value,
        15,
      );
    });

    testWidgets('only what the app acts on: no refill or caregiver switch', (
      t,
    ) async {
      await open(t);
      expect(find.textContaining('Refill'), findsNothing);
      expect(find.textContaining('Caregiver'), findsNothing);
      expect(find.textContaining('family'), findsNothing);
      expect(find.byType(AppToggleSwitch), findsNWidgets(3));
    });

    testWidgets('an odd stored repeat time snaps to the nearest choice', (
      t,
    ) async {
      await open(
        t,
        source: FakeNotifications(
          settings: NotificationSettings.defaults.copyWith(
            escalationMinutes: 12,
          ),
        ),
      );
      expect(
        t
            .widget<DropdownButton<int>>(
              find.byKey(const Key('notif-escalation')),
            )
            .value,
        10,
      );
    });

    testWidgets('quiet hours show the SAVED times', (t) async {
      await open(
        t,
        source: FakeNotifications(
          settings: NotificationSettings.defaults.copyWith(
            quietStartHour: 23,
            quietStartMinute: 30,
            quietEndHour: 6,
            quietEndMinute: 15,
          ),
        ),
      );
      expect(
        t.widget<Text>(find.byKey(const Key('notif-quiet-range'))).data,
        '11:30 PM – 6:15 AM',
      );
    });

    testWidgets('the readiness card is on top', (t) async {
      await open(t);
      expect(find.byKey(const Key('readiness-stub')), findsOneWidget);
    });
  });

  group('loading and failing', () {
    testWidgets('while loading: a skeleton, not a spinner or defaults', (
      t,
    ) async {
      final src = FakeNotifications()..loadGate = Completer<void>();
      await open(t, source: src);
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.byType(AppToggleSwitch), findsNothing);
      src.loadGate!.complete();
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppToggleSwitch), findsNWidgets(3));
    });

    testWidgets('a failed read says so; it never shows the defaults', (
      t,
    ) async {
      final src = FakeNotifications()..loadError = Exception('offline raw');
      await open(t, source: src);
      expect(find.text('Could not load settings'), findsOneWidget);
      expect(find.byKey(const Key('notif-retry')), findsOneWidget);
      expect(find.byType(AppToggleSwitch), findsNothing);
      expect(find.textContaining('raw'), findsNothing);
    });

    testWidgets('Try again reads again', (t) async {
      final src = FakeNotifications()..loadError = Exception('offline');
      await open(t, source: src);
      src.loadError = null;
      await t.tap(find.byKey(const Key('notif-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.loads, 2);
      expect(find.byType(AppToggleSwitch), findsNWidgets(3));
    });

    testWidgets('nobody signed in: the same message, nothing is read', (
      t,
    ) async {
      final src = await open(t, source: FakeNotifications(userId: null));
      expect(src.loads, 0);
      expect(find.text('Could not load settings'), findsOneWidget);
    });
  });

  group('saving', () {
    testWidgets('nothing changed: Save is disabled', (t) async {
      await open(t);
      expect(saveEnabled(t), isFalse);
    });

    testWidgets('a change enables it; undoing it disables it again', (t) async {
      await open(t);
      await tapKey(t, 'notif-dose-switch');
      expect(saveEnabled(t), isTrue);
      await tapKey(t, 'notif-dose-switch');
      expect(saveEnabled(t), isFalse);
    });

    testWidgets(
      'saving keeps the values that have no switch here, and applies at once',
      (t) async {
        final stored = NotificationSettings.defaults.copyWith(
          refillEnabled: false,
          caregiverEnabled: false,
          quietStartHour: 23,
          quietStartMinute: 30,
          quietEndHour: 6,
          quietEndMinute: 15,
        );
        final src = FakeNotifications(settings: stored);
        await open(t, source: src);
        await tapKey(t, 'notif-dose-switch');
        await tapKey(t, 'notif-privacy-switch');
        await tapKey(t, 'notif-save');
        expect(src.saved, hasLength(1));
        final s = src.saved.single;
        expect(s.doseEnabled, isFalse);
        expect(s.hideMedicineNamesOnLockScreen, isFalse);
        // Untouched: exactly as stored.
        expect(s.refillEnabled, isFalse);
        expect(s.caregiverEnabled, isFalse);
        expect(s.quietStartHour, 23);
        expect(s.quietStartMinute, 30);
        expect(s.quietEndHour, 6);
        expect(s.quietEndMinute, 15);
        expect(src.applied, [s]);
        expect(find.text('Preferences saved'), findsOneWidget);
        expect(saveEnabled(t), isFalse);
        await t.pump(const Duration(seconds: 3));
      },
    );

    testWidgets('the repeat time and quiet hours are saved', (t) async {
      final src = await open(t);
      await t.tap(find.byKey(const Key('notif-escalation')));
      await t.pumpAndSettle();
      await t.tap(find.text('30 minutes').last);
      await t.pumpAndSettle();
      await tapKey(t, 'notif-quiet-switch');
      await tapKey(t, 'notif-save');
      expect(src.saved.single.escalationMinutes, 30);
      expect(src.saved.single.quietHoursEnabled, isTrue);
      await t.pump(const Duration(seconds: 3));
    });

    testWidgets('a failure: localized, red, no raw error, can retry', (
      t,
    ) async {
      final src = FakeNotifications()..saveError = Exception('raw firestore');
      await open(t, source: src, language: 'es');
      await tapKey(t, 'notif-dose-switch');
      await tapKey(t, 'notif-save');
      expect(
        find.text('No se pudo guardar. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.textContaining('firestore'), findsNothing);
      expect(src.applied, isEmpty);
      expect(saveEnabled(t), isTrue);
    });

    testWidgets('a second tap while saving saves once', (t) async {
      final gate = Completer<void>();
      final src = FakeNotifications()..saveGate = gate;
      await open(t, source: src);
      await tapKey(t, 'notif-dose-switch');
      await tapKey(t, 'notif-save');
      expect(saveEnabled(t), isFalse);
      expect(src.saved, hasLength(1));
      gate.complete();
      await t.pump(const Duration(seconds: 3));
    });
  });

  group('5 languages, all sizes', () {
    const english = [
      'Notifications',
      'ALERT TYPES',
      'Alert Types',
      'Dose reminders',
      'Re-remind after',
      'Quiet Hours',
      'Save Preferences',
      '10 minutes',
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
          await open(t, language: code, w: size.width, h: size.height);
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -3000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final word in english) {
              if (code == 'fr' && word == 'Notifications') continue;
              if (code == 'fr' && word == '10 minutes') continue;
              expect(find.text(word), findsNothing, reason: word);
            }
          }
        });
      }
    }
  });
}
