import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/dose_zone.dart';
import 'package:med_remind_app/features/calendar/adherence_detail_screen.dart';
import 'package:med_remind_app/features/calendar/calendar_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class Read {
  Read(this.profileId, this.startUtc, this.endUtc);
  final String profileId;
  final DateTime startUtc;
  final DateTime endUtc;
}

class FakeCalendar implements CalendarSource {
  final reads = <Read>[];
  List<Dose> doses = const [];
  Object? error;
  int zoneReads = 0;

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    zoneReads++;
    DoseZone.ensureData();
    return tz.getLocation('Asia/Karachi');
  }

  @override
  Stream<List<Dose>> watchDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) => const Stream.empty();

  @override
  Future<List<Dose>> getDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    reads.add(Read(profileId, startUtc, endUtc));
    if (error != null) throw error!;
    return doses;
  }

  @override
  Future<void> saveMissedReason({
    required String profileId,
    required String doseId,
    required MissedDoseReason reason,
    String? reasonText,
  }) async {}
}

Dose dose(String id, DoseStatus status, {String name = 'Metformin'}) {
  final at = DateTime.utc(2026, 11, 18, 4);
  return Dose(
    id: id,
    profileId: 'p',
    medicationId: 'm',
    medName: name,
    doseLabel: '1 tablet',
    scheduledAt: at,
    missDeadline: at.add(const Duration(minutes: 30)),
    status: status,
    createdAt: at,
  );
}

Future<FakeCalendar> open(
  WidgetTester t, {
  String? profileId = 'p',
  FakeCalendar? source,
  double w = 390,
  double h = 1200,
  Locale? locale,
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
      home: AdherenceDetailScreen(
        source: src,
        profileId: profileId,
        initialEndDate: DateTime(2026, 11, 20),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  return src;
}

void main() {
  DoseZone.ensureData();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('reads the profile it is given', (t) async {
    final src = await open(t, profileId: 'p7');
    expect(src.reads.single.profileId, 'p7');
  });

  testWidgets('the 7 days are cut in the PROFILE zone', (t) async {
    final src = await open(t);
    // 14 to 20 November in Karachi (UTC+5), end exclusive.
    expect(src.reads.single.startUtc, DateTime.utc(2026, 11, 13, 19));
    expect(src.reads.single.endUtc, DateTime.utc(2026, 11, 20, 19));
  });

  testWidgets('a longer range reads again with the right dates', (t) async {
    final src = await open(t);
    await t.tap(find.text('30 Days'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(src.reads, hasLength(2));
    // 22 October to 20 November.
    expect(src.reads.last.startUtc, DateTime.utc(2026, 10, 21, 19));
    expect(src.reads.last.endUtc, DateTime.utc(2026, 11, 20, 19));
  });

  testWidgets('the zone is read once, not on every range change', (t) async {
    final src = await open(t);
    await t.tap(find.text('30 Days'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text('90 Days'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(src.zoneReads, 1);
  });

  testWidgets('only resolved doses count: 2 taken, 1 missed = 67%', (t) async {
    final src = FakeCalendar()
      ..doses = [
        dose('a', DoseStatus.taken),
        dose('b', DoseStatus.taken),
        dose('c', DoseStatus.missed),
        dose('d', DoseStatus.snoozed),
      ];
    await open(t, source: src);
    expect(find.textContaining('67'), findsWidgets);
  });

  testWidgets('a failure shows Try again (no raw exception text)', (t) async {
    final src = FakeCalendar()..error = const AppException.network('boom');
    await open(t, source: src);
    expect(find.byKey(const Key('adherence-retry')), findsOneWidget);
    expect(find.textContaining('Failed to load'), findsNothing);
    expect(find.textContaining('boom'), findsNothing);
  });

  testWidgets('Try again reads again', (t) async {
    final src = FakeCalendar()..error = const AppException.network('boom');
    await open(t, source: src);
    src.error = null;
    await t.tap(find.byKey(const Key('adherence-retry')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('adherence-retry')), findsNothing);
    expect(src.reads, hasLength(2));
  });

  testWidgets('no profile: Try again, nothing is read', (t) async {
    final src = await open(t, profileId: '');
    expect(src.reads, isEmpty);
    expect(src.zoneReads, 0);
    expect(find.byKey(const Key('adherence-retry')), findsOneWidget);
  });

  testWidgets('while loading: skeleton, not a spinner', (t) async {
    final src = FakeCalendar();
    t.view.physicalSize = const Size(780, 2400);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AdherenceDetailScreen(source: src, profileId: 'p'),
      ),
    );
    // The first frame, before the doses answered.
    expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await t.pump(const Duration(milliseconds: 100));
  });
}
