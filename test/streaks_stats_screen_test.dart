import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/dose_engine.dart';
import 'package:med_remind_app/core/dose_zone.dart';
import 'package:med_remind_app/core/streak_history.dart';
import 'package:med_remind_app/features/home/home_dose_source.dart';
import 'package:med_remind_app/features/home/streaks_stats_data.dart';
import 'package:med_remind_app/features/home/streaks_stats_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:timezone/timezone.dart' as tz;

class FakeSource extends HomeDoseSource {
  FakeSource(this.all, {this.zoneName = 'Asia/Karachi'});
  final List<Dose> all;
  final String zoneName;
  final reads = <(DateTime, DateTime)>[];

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    DoseZone.ensureData();
    return tz.getLocation(zoneName);
  }

  @override
  Stream<List<Dose>> watchDoses(String p, DateTime a, DateTime b) =>
      const Stream.empty();

  @override
  Future<List<Dose>> getDosesBetween(String p, DateTime a, DateTime b) async {
    reads.add((a, b));
    return all
        .where((d) => !d.scheduledAt.isBefore(a) && d.scheduledAt.isBefore(b))
        .toList();
  }

  @override
  Future<void> logDose({
    required String profileId,
    required String doseId,
    required DoseStatus status,
    required String loggedBy,
    String? reasonText,
  }) async {}

  @override
  Future<void> undoDose({
    required String profileId,
    required String doseId,
  }) async {}

  @override
  Future<void> snoozeDose({
    required String profileId,
    required String doseId,
    required Duration snoozeDuration,
  }) async {}
}

Dose dose(tz.Location zone, int daysAgo, DoseStatus status) {
  final today = DoseEngine.todayIn(zone);
  final day = DateTime.utc(today.year, today.month, today.day - daysAgo);
  final at = DoseEngine.resolveSlot(zone, day.year, day.month, day.day, 8, 0);
  return Dose(
    id: 'm_${at.millisecondsSinceEpoch}',
    profileId: 'p1',
    medicationId: 'm',
    medName: 'M',
    doseLabel: 'x',
    scheduledAt: at,
    missDeadline: at.add(const Duration(minutes: 30)),
    status: status,
    createdAt: at,
  );
}

Future<void> open(WidgetTester t, FakeSource source) async {
  t.view.physicalSize = const Size(900, 2400);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StreaksStatsScreen(
        userName: 'Mom',
        profileId: 'p1',
        doseSource: source,
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  late tz.Location zone;

  setUp(() {
    DoseZone.ensureData();
    zone = tz.getLocation('Asia/Karachi');
    StreakHistoryRegistry.instance.clear();
  });

  testWidgets('it shows the streak from the profile history', (t) async {
    final source = FakeSource([
      for (var i = 1; i <= 3; i++) dose(zone, i, DoseStatus.taken),
      dose(zone, 0, DoseStatus.taken),
    ]);
    await open(t, source);
    expect(find.textContaining('Failed'), findsNothing);
    expect(
      find.textContaining('4', findRichText: true),
      findsWidgets,
      reason: '3 past days + today',
    );
  });

  testWidgets('opening it again does not read the past again', (t) async {
    final source = FakeSource([
      for (var i = 1; i <= 3; i++) dose(zone, i, DoseStatus.taken),
    ]);
    await open(t, source);
    // 1 read of the past + 1 small read of today.
    expect(source.reads.length, 2);

    await t.pumpWidget(const SizedBox());
    await open(t, source);
    expect(
      source.reads.length,
      3,
      reason: 'only today is read again; the past is shared',
    );
  });

  testWidgets('it uses the history Home already read', (t) async {
    final source = FakeSource([
      for (var i = 1; i <= 3; i++) dose(zone, i, DoseStatus.taken),
    ]);
    // Home reads the past through the shared registry...
    final history = StreakHistoryRegistry.instance.forProfile(
      'p1',
      zone,
      (a, b) => source.getDosesBetween('p1', a, b),
    );
    await history.current(const []);
    expect(source.reads.length, 1);

    // ...and the Streaks screen reads only today.
    await open(t, source);
    expect(source.reads.length, 2);
  });

  testWidgets('a past dose changed elsewhere makes the screen read again', (
    t,
  ) async {
    final past = dose(zone, 2, DoseStatus.missed);
    final source = FakeSource([past]);
    await open(t, source);
    expect(source.reads.length, 2);

    // The dose is marked taken from the calendar (a day before today).
    StreakHistoryRegistry.instance.noteDoseChange('p1', _idFor(zone, 2));
    await t.pumpWidget(const SizedBox());
    await open(t, source);
    expect(source.reads.length, 4, reason: 'past + today, again');
  });

  streaksStatsExtraTests();
}

/// An id shaped like the real ones for the day [daysAgo] (08:00 Karachi).
String _idFor(tz.Location zone, int daysAgo) {
  final today = DoseEngine.todayIn(zone);
  final d = DateTime.utc(today.year, today.month, today.day - daysAgo);
  String two(int v) => v.toString().padLeft(2, '0');
  return 'm_${d.year}${two(d.month)}${two(d.day)}0800';
}

class _FailingSource extends FakeSource {
  _FailingSource() : super(const []);
  int failures = 1;

  @override
  Future<List<Dose>> getDosesBetween(String p, DateTime a, DateTime b) async {
    if (failures > 0) {
      failures--;
      throw StateError('secret internal detail');
    }
    return super.getDosesBetween(p, a, b);
  }
}

Future<void> _openWith(
  WidgetTester t,
  HomeDoseSource source, {
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2400),
  String? userName = 'Mom',
  String? profileId = 'p1',
  Future<void> Function(String text)? share,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StreaksStatsScreen(
        userName: userName,
        profileId: profileId,
        doseSource: source,
        share: share,
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 500));
}

void streaksStatsExtraTests() {
  late tz.Location zone;

  setUp(() {
    DoseZone.ensureData();
    zone = tz.getLocation('Asia/Karachi');
    StreakHistoryRegistry.instance.clear();
  });

  group('the numbers', () {
    test('achievements: one streak tier, the perfect week, one milestone', () {
      List<StreakAchievementKind> of(int cur, int best, int taken) =>
          StreaksStatsData.achievements(
            currentStreak: cur,
            longestStreak: best,
            totalTaken: taken,
          );
      expect(of(0, 0, 0), isEmpty);
      expect(of(0, 0, 1), [StreakAchievementKind.firstSteps]);
      expect(of(3, 3, 5), [
        StreakAchievementKind.streak3,
        StreakAchievementKind.firstSteps,
      ]);
      expect(of(7, 7, 30), [
        StreakAchievementKind.streak7,
        StreakAchievementKind.perfectWeek,
        StreakAchievementKind.consistency,
      ]);
      expect(of(14, 14, 1).first, StreakAchievementKind.streak14);
      expect(of(45, 45, 1).first, StreakAchievementKind.streak30);
      expect(of(0, 9, 1), contains(StreakAchievementKind.perfectWeek));
    });

    test('the trend has one point per day and counts taken over decided', () {
      final doses = [
        dose(zone, 0, DoseStatus.taken),
        dose(zone, 1, DoseStatus.taken),
      ];
      List<StreakTrendPoint> trend(StreakTrendRange range) =>
          StreaksStatsData.trend(
            doses: doses,
            zone: zone,
            range: range,
            now: DateTime.now(),
          );
      expect(trend(StreakTrendRange.thirtyDays), hasLength(30));
      expect(trend(StreakTrendRange.ninetyDays), hasLength(90));
      final thirty = trend(StreakTrendRange.thirtyDays);
      expect(thirty.last.percent, 100, reason: 'today: 1 of 1');
      expect(thirty[28].percent, 100, reason: 'yesterday: 1 of 1');
      expect(thirty.first.percent, 0, reason: 'nothing that day');
    });

    test('a missed dose lowers that day', () {
      final doses = [
        dose(zone, 0, DoseStatus.taken),
        dose(zone, 2, DoseStatus.missed),
      ];
      final points = StreaksStatsData.trend(
        doses: doses,
        zone: zone,
        range: StreakTrendRange.thirtyDays,
        now: DateTime.now(),
      );
      expect(points.last.percent, 100);
      expect(points[27].percent, 0, reason: 'two days ago: 0 of 1');
    });
  });

  group('the screen', () {
    testWidgets('no name is invented when none is given', (t) async {
      await _openWith(
        t,
        FakeSource([dose(zone, 0, DoseStatus.taken)]),
        userName: null,
      );
      expect(find.textContaining('Sarah'), findsNothing);
      final title = t.widget<Text>(
        find.byKey(const Key('streaks-banner-title')),
      );
      expect(title.data, '🔥 Keep it up!');
    });

    testWidgets('the banner uses the name; no streak: it encourages a start', (
      t,
    ) async {
      await _openWith(t, FakeSource([dose(zone, 0, DoseStatus.taken)]));
      expect(
        t.widget<Text>(find.byKey(const Key('streaks-banner-title'))).data,
        '🔥 Keep it up, Mom!',
      );

      StreakHistoryRegistry.instance.clear();
      await t.pumpWidget(const SizedBox());
      await _openWith(t, FakeSource(const []));
      expect(
        t.widget<Text>(find.byKey(const Key('streaks-banner-title'))).data,
        'Every dose counts, Mom',
      );
      expect(find.text('No streak yet'), findsOneWidget);
      expect(find.text('Keep going to unlock achievements'), findsOneWidget);
    });

    testWidgets('Share opens the share sheet with the real numbers', (t) async {
      String? sent;
      await _openWith(
        t,
        FakeSource([
          for (var i = 0; i <= 3; i++) dose(zone, i, DoseStatus.taken),
        ]),
        share: (text) async => sent = text,
      );
      await t.tap(find.byKey(const Key('streaks-share')));
      await t.pump();
      expect(sent, isNotNull);
      expect(sent, contains('4 Days'));
      expect(sent, contains('100%'));
      expect(sent, isNot(contains('Mom')), reason: 'no name is shared');
    });

    testWidgets('a share that fails says so', (t) async {
      await _openWith(
        t,
        FakeSource([dose(zone, 0, DoseStatus.taken)]),
        share: (_) async => throw StateError('no sheet'),
      );
      await t.tap(find.byKey(const Key('streaks-share')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Could not open sharing. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed load shows a plain message and Try again works', (
      t,
    ) async {
      final source = _FailingSource();
      await _openWith(t, source);
      expect(find.byKey(const Key('streaks-error')), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);

      await t.tap(find.byKey(const Key('streaks-retry')));
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('streaks-error')), findsNothing);
      expect(find.byKey(const Key('streaks-current')), findsOneWidget);
    });

    testWidgets('no profile selected: it says so', (t) async {
      await _openWith(t, FakeSource(const []), profileId: null);
      expect(find.text('No profile is selected.'), findsOneWidget);
      expect(find.byKey(const Key('streaks-retry')), findsNothing);
    });

    testWidgets('the 30 / 90 day switch is there and tappable', (t) async {
      await _openWith(t, FakeSource([dose(zone, 0, DoseStatus.taken)]));
      await t.tap(find.byKey(const Key('streaks-range-90')));
      await t.pump();
      expect(find.byKey(const Key('streaks-range-30')), findsOneWidget);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          await _openWith(
            t,
            FakeSource([
              for (var i = 0; i <= 8; i++) dose(zone, i, DoseStatus.taken),
            ]),
            locale: Locale(code),
            size: size,
          );
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.streaksCurrent), findsOneWidget);
          expect(find.text(l10n.streaksTitle), findsOneWidget);
          expect(find.text(l10n.streaksAchievements), findsOneWidget);
          expect(find.text(l10n.streaksAchStreakTitle(7)), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Current Streak'), findsNothing);
          }
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
