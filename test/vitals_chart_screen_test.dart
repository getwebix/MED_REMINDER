import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/vitals/vital_types.dart';
import 'package:med_remind_app/features/home/vitals_chart_data.dart';
import 'package:med_remind_app/features/home/vitals_chart_parts.dart';
import 'package:med_remind_app/features/home/vitals_chart_screen.dart';
import 'package:med_remind_app/features/home/vitals_data.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

VitalChartReading reading(
  int daysAgo,
  double primary, {
  double? secondary,
  double? pulse,
  int hour = 8,
}) {
  final now = DateTime.now();
  return VitalChartReading(
    recordedAt: DateTime(now.year, now.month, now.day - daysAgo, hour),
    primaryValue: primary,
    secondaryValue: secondary,
    pulse: pulse,
  );
}

class Calls {
  final ranges = <VitalChartRange>[];
  final kinds = <VitalKind>[];
}

Future<void> openChart(
  WidgetTester t, {
  VitalType type = VitalType.bloodPressure,
  List<VitalChartReading> points = const [],
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2600),
  String? profileId = 'p1',
  Calls? calls,
  Object? failWith,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  var failed = failWith == null;
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: VitalsChartScreen(
        userName: 'Mom',
        vitalType: type,
        profileId: profileId,
        loader: (member, kind, range) async {
          calls?.ranges.add(range);
          calls?.kinds.add(kind);
          if (!failed) {
            failed = true;
            throw StateError('secret detail');
          }
          return points;
        },
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  group('the numbers', () {
    test('status: blood pressure bands, glucose and heart rate bands', () {
      VitalChartStatus bp(double s, double d) => VitalsChartData.statusFor(
        VitalType.bloodPressure,
        reading(0, s, secondary: d),
      );
      expect(bp(110, 70), VitalChartStatus.normal);
      expect(bp(125, 75), VitalChartStatus.elevated);
      expect(bp(135, 75), VitalChartStatus.review);
      expect(bp(110, 85), VitalChartStatus.review);
      expect(
        VitalsChartData.statusFor(VitalType.bloodGlucose, reading(0, 95)),
        VitalChartStatus.normal,
      );
      expect(
        VitalsChartData.statusFor(VitalType.bloodGlucose, reading(0, 200)),
        VitalChartStatus.review,
      );
      expect(
        VitalsChartData.statusFor(VitalType.heartRate, reading(0, 55)),
        VitalChartStatus.review,
      );
      expect(
        VitalsChartData.statusFor(VitalType.weight, reading(0, 70)),
        VitalChartStatus.recorded,
      );
    });

    test('trend: needs two readings; weight moves at 1 kg, the rest at 3', () {
      expect(
        VitalsChartData.trendKind(VitalType.weight, [reading(1, 70)]),
        VitalTrendKind.notEnough,
      );
      expect(
        VitalsChartData.trendKind(VitalType.weight, [
          reading(5, 70),
          reading(0, 70.6),
        ]),
        VitalTrendKind.stable,
      );
      expect(
        VitalsChartData.trendKind(VitalType.weight, [
          reading(5, 70),
          reading(0, 71.5),
        ]),
        VitalTrendKind.up,
      );
      expect(
        VitalsChartData.trendKind(VitalType.heartRate, [
          reading(5, 80),
          reading(0, 70),
        ]),
        VitalTrendKind.down,
      );
      expect(
        VitalsChartData.trendKind(VitalType.heartRate, [
          reading(5, 80),
          reading(0, 82),
        ]),
        VitalTrendKind.stable,
      );
    });

    test('detail: inside / outside the band, none for weight', () {
      VitalDetailKind of(VitalType t, double last) =>
          VitalsChartData.detailKind(t, [reading(3, 80), reading(0, last)]);
      expect(of(VitalType.heartRate, 72), VitalDetailKind.inRange);
      expect(of(VitalType.heartRate, 130), VitalDetailKind.outOfRange);
      expect(of(VitalType.weight, 70), VitalDetailKind.noRange);
      expect(
        VitalsChartData.detailKind(VitalType.heartRate, [reading(0, 72)]),
        VitalDetailKind.notEnough,
      );
    });
  });

  group('the screen', () {
    testWidgets('shows the latest reading, its status and the average', (
      t,
    ) async {
      await openChart(
        t,
        points: [
          reading(3, 120, secondary: 80),
          reading(0, 110, secondary: 70, pulse: 64),
        ],
      );
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-chart-latest-value'))).data,
        '110/70',
      );
      expect(find.text('Normal'), findsOneWidget);
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-chart-average'))).data,
        'AVG 115/75',
      );
      expect(find.text('Pulse 64 bpm'), findsOneWidget);
      expect(find.textContaining('Today,'), findsOneWidget);
    });

    testWidgets('no pulse is invented when the reading has none', (t) async {
      await openChart(
        t,
        points: [
          reading(3, 120, secondary: 80),
          reading(0, 110, secondary: 70),
        ],
      );
      expect(find.byKey(const Key('vitals-chart-pulse')), findsNothing);
      expect(find.textContaining('Pulse'), findsNothing);
      expect(find.textContaining('72'), findsNothing);
    });

    testWidgets('no readings: it says so, with no latest value', (t) async {
      await openChart(t);
      expect(
        find.text('No readings available for this period.'),
        findsOneWidget,
      );
      expect(find.text('No latest reading available.'), findsOneWidget);
      expect(find.text('Add more readings to build a trend.'), findsOneWidget);
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-chart-average'))).data,
        'AVG —',
      );
    });

    testWidgets('trend sentence is plain and the detail does not diagnose', (
      t,
    ) async {
      await openChart(
        t,
        type: VitalType.heartRate,
        points: [reading(5, 70), reading(0, 130)],
      );
      expect(find.text('Heart rate rose over the last 7 days'), findsOneWidget);
      expect(
        find.text(
          'Your latest reading is outside the reference range shown on the chart. If you are worried, talk to your doctor.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('slightly'), findsNothing);
      expect(find.textContaining('comfortably'), findsNothing);
    });

    testWidgets('switching the range loads that range for that vital', (
      t,
    ) async {
      final calls = Calls();
      await openChart(t, type: VitalType.weight, calls: calls);
      expect(calls.ranges, [VitalChartRange.days7]);
      expect(calls.kinds, [VitalKind.weight]);

      await t.tap(find.byKey(const Key('vitals-chart-range-90')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(calls.ranges.last, VitalChartRange.days90);

      await t.tap(find.byKey(const Key('vitals-chart-range-365')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(calls.ranges.last, VitalChartRange.days365);
    });

    testWidgets('tapping the chart shows the nearest reading', (t) async {
      await openChart(
        t,
        type: VitalType.weight,
        points: [reading(4, 70.0), reading(2, 71.0), reading(0, 72.5)],
      );
      expect(find.byKey(const Key('vitals-chart-selected')), findsNothing);
      final box = t.getRect(find.byType(VitalsChartCard));
      // A tap near the right end of the chart area picks the newest reading.
      await t.tapAt(Offset(box.right - 30, box.top + 150));
      await t.pump();
      expect(find.byKey(const Key('vitals-chart-selected')), findsOneWidget);
      expect(find.textContaining('72.5 kg'), findsWidgets);
    });

    testWidgets('a failed load: plain message, no raw error, Try Again works', (
      t,
    ) async {
      await openChart(
        t,
        type: VitalType.heartRate,
        failWith: StateError('x'),
        points: [reading(0, 72)],
      );
      expect(find.byKey(const Key('vitals-chart-error')), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);

      await t.tap(find.byKey(const Key('vitals-chart-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('vitals-chart-error')), findsNothing);
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-chart-latest-value'))).data,
        '72',
      );
    });

    testWidgets('no profile selected: it says so and reads nothing', (t) async {
      final calls = Calls();
      await openChart(t, profileId: null, calls: calls);
      expect(
        find.text('No profile is selected. Please go back and try again.'),
        findsOneWidget,
      );
      expect(calls.ranges, isEmpty);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        for (final type in [VitalType.bloodPressure, VitalType.weight]) {
          testWidgets(
            '$code ${size.width.toInt()}x${size.height.toInt()} ${type.name}',
            (t) async {
              await openChart(
                t,
                type: type,
                locale: Locale(code),
                size: size,
                points: [
                  reading(6, 118, secondary: 78, pulse: 70),
                  reading(3, 124, secondary: 80, pulse: 72),
                  reading(0, 131, secondary: 84, pulse: 75),
                ],
              );
              final l10n = await AppLocalizations.delegate.load(Locale(code));
              expect(
                find.text(VitalsChartWords.title(l10n, type)),
                findsOneWidget,
              );
              expect(find.text(l10n.vitalsChartLatest), findsOneWidget);
              expect(find.text(l10n.vitalsChartLogNew), findsOneWidget);
              expect(find.text(l10n.vitalsChartBack), findsOneWidget);
              if (code != 'en') {
                expect(find.text('Latest Reading'), findsNothing);
                expect(find.text('Log New Reading'), findsNothing);
              }
              expect(t.takeException(), isNull);
            },
          );
        }
      }
    }
  });
}
