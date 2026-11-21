import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/dose_zone.dart';
import 'package:med_remind_app/core/medicine_type.dart';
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
  List<Dose> previous = const [];
  Object? error;
  Object? previousError;
  Map<String, MedicineType> types = const {};
  Object? typesError;
  int zoneReads = 0;

  @override
  Future<Map<String, MedicineType>> medicineTypes(String profileId) async {
    if (typesError != null) throw typesError!;
    return types;
  }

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
    // Every load reads the period, then the period before it.
    final isPrevious = reads.length.isEven;
    if (isPrevious) {
      if (previousError != null) throw previousError!;
      return previous;
    }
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
    expect(src.reads.map((r) => r.profileId), ['p7', 'p7']);
  });

  testWidgets('the 7 days are cut in the PROFILE zone', (t) async {
    final src = await open(t);
    // 14 to 20 November in Karachi (UTC+5), end exclusive.
    expect(src.reads.first.startUtc, DateTime.utc(2026, 11, 13, 19));
    expect(src.reads.first.endUtc, DateTime.utc(2026, 11, 20, 19));
    // The period before: 7 to 13 November.
    expect(src.reads.last.startUtc, DateTime.utc(2026, 11, 6, 19));
    expect(src.reads.last.endUtc, DateTime.utc(2026, 11, 13, 19));
  });

  testWidgets('a longer range reads again with the right dates', (t) async {
    final src = await open(t);
    await t.tap(find.text('30 Days'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(src.reads, hasLength(4));
    // 22 October to 20 November, and the 30 days before it.
    expect(src.reads[2].startUtc, DateTime.utc(2026, 10, 21, 19));
    expect(src.reads[2].endUtc, DateTime.utc(2026, 11, 20, 19));
    expect(src.reads[3].startUtc, DateTime.utc(2026, 9, 21, 19));
    expect(src.reads[3].endUtc, DateTime.utc(2026, 10, 21, 19));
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
    expect(src.reads.length, greaterThanOrEqualTo(2));
  });

  testWidgets('no profile: Try again, nothing is read', (t) async {
    final src = await open(t, profileId: '');
    expect(src.reads, isEmpty);
    expect(src.zoneReads, 0);
    expect(find.byKey(const Key('adherence-retry')), findsOneWidget);
  });

  group('pictures', () {
    testWidgets('a known kind of medicine shows its photo', (t) async {
      final src = FakeCalendar()
        ..doses = [dose('a', DoseStatus.taken)]
        ..types = {'m': MedicineType.liquid};
      await open(t, source: src);
      expect(find.byKey(const Key('medicine-photo')), findsOneWidget);
    });

    testWidgets('unknown kind: a plain icon', (t) async {
      final src = FakeCalendar()
        ..doses = [dose('a', DoseStatus.taken)]
        ..typesError = StateError('x');
      await open(t, source: src);
      expect(find.byKey(const Key('medicine-photo')), findsNothing);
      expect(find.byKey(const Key('medicine-avatar-plain')), findsOneWidget);
      expect(find.text('Metformin'), findsOneWidget);
    });
  });

  group('comparison and medicine filter', () {
    testWidgets('no invented comparison when there is nothing before', (
      t,
    ) async {
      final src = FakeCalendar()..doses = [dose('a', DoseStatus.taken)];
      await open(t, source: src);
      expect(find.byKey(const Key('adherence-change')), findsNothing);
      expect(find.textContaining('prior period'), findsNothing);
      expect(find.textContaining('82'), findsNothing);
    });

    testWidgets('a real comparison with the period before', (t) async {
      final src = FakeCalendar()
        ..doses = [
          dose('a', DoseStatus.taken),
          dose('b', DoseStatus.taken),
          dose('c', DoseStatus.missed),
        ]
        ..previous = [
          dose('p', DoseStatus.taken),
          dose('q', DoseStatus.missed),
        ];
      await open(t, source: src);
      expect(find.text('+17% vs previous period'), findsOneWidget);
    });

    testWidgets('worse than before is shown with a minus', (t) async {
      final src = FakeCalendar()
        ..doses = [dose('a', DoseStatus.taken), dose('b', DoseStatus.missed)]
        ..previous = [dose('p', DoseStatus.taken)];
      await open(t, source: src);
      expect(find.text('-50% vs previous period'), findsOneWidget);
    });

    testWidgets('the period before cannot be read: figures still show', (
      t,
    ) async {
      final src = FakeCalendar()
        ..doses = [dose('a', DoseStatus.taken)]
        ..previousError = const AppException.network('x');
      await open(t, source: src);
      expect(find.byKey(const Key('adherence-retry')), findsNothing);
      expect(find.byKey(const Key('adherence-change')), findsNothing);
      expect(find.textContaining('100'), findsWidgets);
    });

    testWidgets('choosing a medicine narrows the figures', (t) async {
      final src = FakeCalendar()
        ..doses = [
          dose(
            'a',
            DoseStatus.taken,
            name: 'Aspirin',
          ).copyWith(medicationId: 'x'),
          dose(
            'b',
            DoseStatus.missed,
            name: 'Metformin',
          ).copyWith(medicationId: 'y'),
        ];
      await open(t, source: src);
      expect(find.text('Aspirin'), findsOneWidget);
      expect(find.text('Metformin'), findsOneWidget);
      await t.tap(find.byKey(const Key('adherence-filter')));
      await t.pumpAndSettle();
      await t.tap(find.text('Aspirin').last);
      await t.pumpAndSettle();
      expect(find.text('Metformin'), findsNothing);
      expect(find.text('100%'), findsWidgets);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          final src = FakeCalendar()
            ..doses = [
              dose('a', DoseStatus.taken),
              dose('b', DoseStatus.missed, name: 'Metformin extended release'),
              dose('c', DoseStatus.skipped),
            ]
            ..previous = [dose('p', DoseStatus.taken)];
          await open(
            t,
            source: src,
            locale: Locale(code),
            w: size.width,
            h: size.height,
          );
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final english in [
              'Adherence Detail',
              'Overall Adherence',
              'Per Medication',
              'Export This View to Reports',
              '7 Days',
              '30 Days',
              'Taken',
              'Missed',
              'Skipped',
              'All Meds',
            ]) {
              expect(find.text(english), findsNothing, reason: english);
            }
            expect(find.textContaining('vs previous'), findsNothing);
            expect(find.textContaining('GOAL'), findsNothing);
          }
        });
      }
    }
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
