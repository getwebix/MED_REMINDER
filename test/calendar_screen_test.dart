import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/dose_zone.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/calendar/calendar_screen.dart';
import 'package:med_remind_app/features/calendar/calendar_source.dart';
import 'package:med_remind_app/features/home/notifications_inbox_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class Watch {
  Watch(this.profileId, this.startUtc, this.endUtc);
  final String profileId;
  final DateTime startUtc;
  final DateTime endUtc;
  final controller = StreamController<List<Dose>>.broadcast();
}

class FakeCalendar implements CalendarSource {
  FakeCalendar({this.zoneName = 'Asia/Karachi'});

  final String zoneName;
  final watches = <Watch>[];
  Object? zoneError;
  int zoneReads = 0;

  Watch get last => watches.last;

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    zoneReads++;
    if (zoneError != null) throw zoneError!;
    DoseZone.ensureData();
    return tz.getLocation(zoneName);
  }

  @override
  Stream<List<Dose>> watchDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) {
    final w = Watch(profileId, startUtc, endUtc);
    watches.add(w);
    return w.controller.stream;
  }

  @override
  Future<List<Dose>> getDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) async => const [];

  @override
  Future<void> saveMissedReason({
    required String profileId,
    required String doseId,
    required MissedDoseReason reason,
    String? reasonText,
  }) async {}
}

Dose dose(
  String id,
  String name,
  DateTime atUtc, {
  DoseStatus status = DoseStatus.taken,
}) {
  return Dose(
    id: id,
    profileId: 'p',
    medicationId: 'm',
    medName: name,
    doseLabel: '1 tablet',
    scheduledAt: atUtc,
    missDeadline: atUtc.add(const Duration(minutes: 30)),
    status: status,
    createdAt: atUtc,
  );
}

Future<FakeCalendar> open(
  WidgetTester t, {
  String? profileId = 'p',
  FakeCalendar? source,
  DateTime? now,
  double w = 390,
  double h = 844,
  Locale? locale,
  Future<int> Function(String)? unseen,
}) async {
  final src = source ?? FakeCalendar();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CalendarScreen(
        source: src,
        profileId: profileId,
        // 08:00 on 20 Nov 2026 in Karachi.
        clock: () => now ?? DateTime.utc(2026, 11, 20, 3),
        unseenNotifications: unseen ?? (_) async => 0,
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return src;
}

void main() {
  DoseZone.ensureData();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('which profile and which days', () {
    testWidgets('the profile it is given is the one read', (t) async {
      final src = await open(t, profileId: 'p7');
      expect(src.watches.single.profileId, 'p7');
    });

    testWidgets('the month is cut in the PROFILE zone', (t) async {
      final src = await open(t);
      // November 2026 in Karachi (UTC+5).
      expect(src.last.startUtc, DateTime.utc(2026, 10, 31, 19));
      expect(src.last.endUtc, DateTime.utc(2026, 11, 30, 19));
    });

    testWidgets('a dose just after midnight in the zone is on that day', (
      t,
    ) async {
      final src = await open(t);
      // 20:00 UTC on the 19th = 01:00 on the 20th in Karachi = today.
      src.last.controller.add([
        dose('d1', 'Metformin', DateTime.utc(2026, 11, 19, 20)),
      ]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Metformin'), findsOneWidget);
      expect(find.textContaining('Today'), findsWidgets);
    });

    testWidgets('the same dose is on the earlier day in a UTC profile', (
      t,
    ) async {
      final src = await open(
        t,
        source: FakeCalendar(zoneName: 'Europe/London'),
      );
      src.last.controller.add([
        dose('d1', 'Metformin', DateTime.utc(2026, 11, 19, 20)),
      ]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      // Today (20 Nov, UTC) has no doses; the dose is on the 19th.
      expect(find.text('Metformin'), findsNothing);
    });

    testWidgets('"today" is the profile today, not the phone today', (t) async {
      // 20:00 UTC on the 19th: still the 19th in UTC, the 20th in Karachi.
      await open(t, now: DateTime.utc(2026, 11, 19, 20));
      expect(find.textContaining('Today · Nov 20'), findsOneWidget);
    });

    testWidgets('the selected profile is used when none is given, and a '
        'change of profile is followed', (t) async {
      await ProfileController.instance.selectProfile(
        memberId: 'a',
        displayName: 'A',
      );
      final src = await open(t, profileId: null);
      expect(src.watches.map((w) => w.profileId), ['a']);

      await ProfileController.instance.selectProfile(
        memberId: 'b',
        displayName: 'B',
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.watches.map((w) => w.profileId), ['a', 'b']);
    });

    testWidgets('a new name for the same profile does not read again', (
      t,
    ) async {
      await ProfileController.instance.selectProfile(
        memberId: 'a',
        displayName: 'A',
      );
      final src = await open(t, profileId: null);
      await ProfileController.instance.selectProfile(
        memberId: 'a',
        displayName: 'A renamed',
      );
      await t.pump();
      expect(src.watches, hasLength(1));
    });

    testWidgets('next month asks for next month', (t) async {
      final src = await open(t);
      await t.tap(find.byIcon(Icons.chevron_right_rounded));
      await t.pump();
      expect(src.watches, hasLength(2));
      // December 2026 in Karachi.
      expect(src.last.startUtc, DateTime.utc(2026, 11, 30, 19));
      expect(src.last.endUtc, DateTime.utc(2026, 12, 31, 19));
    });
  });

  group('the bell', () {
    testWidgets('no red dot when nothing is new', (t) async {
      await open(t);
      expect(find.byKey(const Key('calendar-bell-dot')), findsNothing);
    });

    testWidgets('a red dot when there is something new', (t) async {
      await open(t, unseen: (_) async => 2);
      await t.pump();
      expect(find.byKey(const Key('calendar-bell-dot')), findsOneWidget);
    });

    testWidgets('it opens Notifications', (t) async {
      await open(t);
      await t.tap(find.byKey(const Key('calendar-bell')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(NotificationsInboxScreen), findsOneWidget);
    });

    testWidgets('it asks about the profile that is shown', (t) async {
      final asked = <String>[];
      await open(
        t,
        profileId: 'p7',
        unseen: (id) async {
          asked.add(id);
          return 0;
        },
      );
      expect(asked, ['p7']);
    });
  });

  group('states', () {
    testWidgets('no profile: says so, reads nothing', (t) async {
      final src = await open(t, profileId: '');
      expect(src.watches, isEmpty);
      expect(src.zoneReads, 0);
      expect(find.text('No profile found'), findsOneWidget);
    });

    testWidgets('the zone cannot be read: Try again, and it works', (t) async {
      final src = FakeCalendar()..zoneError = const AppException.network('x');
      await open(t, source: src);
      expect(find.byKey(const Key('calendar-retry')), findsOneWidget);
      src.zoneError = null;
      await t.tap(find.byKey(const Key('calendar-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('calendar-retry')), findsNothing);
      expect(src.watches, hasLength(1));
    });

    testWidgets('a stream error keeps the doses and shows a bar', (t) async {
      final src = await open(t);
      src.last.controller.add([
        dose('d1', 'Metformin', DateTime.utc(2026, 11, 19, 20)),
      ]);
      await t.pump();
      src.last.controller.addError(const AppException.network('x'));
      await t.pump();
      expect(find.byKey(const Key('calendar-month-error')), findsOneWidget);
      expect(find.text('Metformin'), findsOneWidget);
    });

    testWidgets('the bar goes away when the stream recovers', (t) async {
      final src = await open(t);
      src.last.controller.addError(const AppException.network('x'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('calendar-month-error')), findsOneWidget);
      src.last.controller.add(const []);
      await t.pump();
      expect(find.byKey(const Key('calendar-month-error')), findsNothing);
    });

    testWidgets('leaving the screen closes the stream', (t) async {
      final src = await open(t);
      await t.pumpWidget(const SizedBox());
      expect(src.last.controller.hasListener, isFalse);
    });
  });
}
