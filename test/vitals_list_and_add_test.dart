import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/services/health_sync_service.dart';
import 'package:med_remind_app/core/vitals/health_sync_mapper.dart';
import 'package:med_remind_app/core/vitals/vital_models.dart';
import 'package:med_remind_app/core/vitals/vital_types.dart';
import 'package:med_remind_app/features/home/add_vitals_entry_data.dart';
import 'package:med_remind_app/features/home/add_vitals_entry_screen.dart';
import 'package:med_remind_app/features/home/vitals_data.dart';
import 'package:med_remind_app/features/home/vitals_list_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

VitalReading reading(
  VitalKind kind,
  double value, {
  double? value2,
  double? pulse,
  int daysAgo = 0,
  int hour = 8,
}) {
  final now = DateTime.now();
  return VitalReading(
    kind: kind,
    value: value,
    value2: value2,
    pulse: pulse,
    measuredAt: DateTime(now.year, now.month, now.day - daysAgo, hour),
  );
}

class _Source implements HealthDataSource {
  _Source(this.access);
  final HealthAccess access;

  @override
  VitalSource get source => VitalSource.healthConnect;

  @override
  Future<HealthAccess> ensureAccess() async => access;

  @override
  Future<List<RawHealthSample>> read(DateTime from, DateTime to) async =>
      const [];
}

class _Store implements HealthSyncStateStore {
  @override
  Future<DateTime?> lastSync(String memberId) async => null;

  @override
  Future<void> saveLastSync(String memberId, DateTime at) async {}
}

HealthSyncService fakeSync({bool pro = false, HealthAccess? access}) {
  return HealthSyncService(
    source: _Source(access ?? HealthAccess.granted),
    store: _Store(),
    isPro: () async => pro,
    importer: (m, r) async => throw StateError('not used'),
  );
}

Widget host(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

Future<void> settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

void size(WidgetTester t, Size s) {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
}

Future<void> openList(
  WidgetTester t, {
  Map<VitalKind, List<VitalReading>> data = const {},
  Locale locale = const Locale('en'),
  Size screen = const Size(900, 2600),
  String? profileId = 'p1',
  Object? failFirst,
  HealthSyncService? sync,
}) async {
  size(t, screen);
  var failed = failFirst == null;
  await t.pumpWidget(
    host(
      VitalsListScreen(
        key: UniqueKey(),
        userName: 'Mom',
        profileId: profileId,
        healthSync: sync ?? fakeSync(),
        loader: (member) async {
          if (!failed) {
            failed = true;
            throw StateError('secret detail');
          }
          return data;
        },
      ),
      locale: locale,
    ),
  );
  await settle(t);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Vitals List', () {
    testWidgets('one card per vital with readings; nothing made up', (t) async {
      await openList(
        t,
        data: {
          VitalKind.bloodPressure: [
            reading(VitalKind.bloodPressure, 126, value2: 82),
            reading(VitalKind.bloodPressure, 120, value2: 80, daysAgo: 2),
          ],
          VitalKind.weight: [reading(VitalKind.weight, 72.4, daysAgo: 1)],
        },
      );
      expect(
        t
            .widget<Text>(find.byKey(const Key('vitals-value-bloodPressure')))
            .data,
        '126/82',
      );
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-value-weight'))).data,
        '72.4',
      );
      expect(find.text('2 Metrics Tracked'), findsOneWidget);
      expect(find.text('Target: <120/80'), findsOneWidget);
      expect(find.text('First reading'), findsOneWidget);
      expect(find.text('1 of 2 metrics logged today'), findsOneWidget);
      // No glucose or heart rate card was invented.
      expect(find.byKey(const Key('vitals-card-bloodGlucose')), findsNothing);
      expect(find.byKey(const Key('vitals-card-heartRate')), findsNothing);
    });

    testWidgets('no made-up claims: no "Caregiver Sync", no "Active" badge', (
      t,
    ) async {
      await openList(
        t,
        data: {
          VitalKind.heartRate: [reading(VitalKind.heartRate, 70)],
        },
      );
      expect(find.textContaining('Caregiver'), findsNothing);
      expect(find.text('Active'), findsNothing);
      expect(find.text('Trends'), findsNothing);
      expect(find.byKey(const Key('vitals-profile-name')), findsOneWidget);
      expect(
        t.widget<Text>(find.byKey(const Key('vitals-profile-name'))).data,
        'Mom',
      );
    });

    testWidgets('empty: it says so and the summary says nothing is logged', (
      t,
    ) async {
      await openList(t);
      expect(find.byKey(const Key('vitals-empty')), findsOneWidget);
      expect(find.text('No vitals logged yet'), findsOneWidget);
      expect(find.byKey(const Key('vitals-logged-today')), findsNothing);
    });

    testWidgets('a failed load: plain message, no raw error, Try Again works', (
      t,
    ) async {
      await openList(
        t,
        failFirst: StateError('x'),
        data: {
          VitalKind.heartRate: [reading(VitalKind.heartRate, 70)],
        },
      );
      expect(find.byKey(const Key('vitals-error')), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      await t.tap(find.byKey(const Key('vitals-retry')));
      await settle(t);
      expect(find.byKey(const Key('vitals-error')), findsNothing);
      expect(find.byKey(const Key('vitals-card-heartRate')), findsOneWidget);
    });

    testWidgets('no profile: its own message, not "no readings yet"', (
      t,
    ) async {
      await openList(t, profileId: null);
      expect(find.byKey(const Key('vitals-no-profile')), findsOneWidget);
      expect(find.byKey(const Key('vitals-empty')), findsNothing);
    });

    testWidgets('the + opens Log Vitals; a card opens its chart', (t) async {
      await openList(
        t,
        data: {
          VitalKind.heartRate: [reading(VitalKind.heartRate, 70)],
        },
      );
      await t.tap(find.byKey(const Key('vitals-add')));
      await t.pumpAndSettle();
      expect(find.text('Log Vitals'), findsWidgets);
      await t.tap(find.byKey(const Key('vitals-cancel')));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('vitals-card-heartRate')));
      await t.pumpAndSettle();
      expect(find.text('Heart Rate Trend'), findsOneWidget);
    });

    testWidgets('Sync now: not Pro -> the Pro dialog', (t) async {
      await openList(t, sync: fakeSync(pro: false));
      await t.tap(find.byKey(const Key('vitals-sync')));
      await settle(t);
      expect(find.text('Health sync is part of the Pro plan.'), findsOneWidget);
    });

    testWidgets('Sync now: permission denied -> a plain message', (t) async {
      await openList(t, sync: fakeSync(pro: true, access: HealthAccess.denied));
      await t.tap(find.byKey(const Key('vitals-sync')));
      await settle(t);
      expect(find.textContaining('Permission was not granted'), findsOneWidget);
    });
  });

  group('Log Vitals', () {
    Future<List<VitalReading>> openAdd(
      WidgetTester t, {
      VitalType type = VitalType.bloodPressure,
      Locale locale = const Locale('en'),
      Size screen = const Size(900, 2600),
      String? profileId = 'p1',
      VitalReading? latest,
      Object? saveError,
      List<Object?>? results,
    }) async {
      size(t, screen);
      final saved = <VitalReading>[];
      await t.pumpWidget(
        host(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  key: const Key('open'),
                  onPressed: () async {
                    final r = await Navigator.of(context).push(
                      MaterialPageRoute<Object?>(
                        builder: (_) => AddVitalsEntryScreen(
                          userName: 'Mom',
                          initialType: type,
                          profileId: profileId,
                          loadLatest: (m, k) async => latest,
                          save: (m, r) async {
                            if (saveError != null) throw saveError;
                            saved.add(r);
                          },
                        ),
                      ),
                    );
                    results?.add(r);
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          locale: locale,
        ),
      );
      await t.tap(find.byKey(const Key('open')));
      await t.pumpAndSettle();
      return saved;
    }

    String textOf(WidgetTester t, String key) {
      final finder = find.byKey(Key(key));
      final direct = t.widget(finder);
      if (direct is Text) return direct.data ?? '';
      return t
              .widget<Text>(
                find.descendant(of: finder, matching: find.byType(Text)),
              )
              .data ??
          '';
    }

    testWidgets('nothing is pre-filled and nothing is claimed', (t) async {
      await openAdd(t);
      expect(
        t
            .widget<TextField>(find.byKey(const Key('vitals-primary')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        t
            .widget<TextField>(find.byKey(const Key('vitals-secondary')))
            .controller!
            .text,
        isEmpty,
      );
      expect(find.textContaining('Bluetooth'), findsNothing);
      expect(find.textContaining('care team'), findsNothing);
      expect(find.textContaining('Syncs automatically'), findsNothing);
      expect(find.byKey(const Key('vitals-status')), findsNothing);
    });

    testWidgets('blood pressure has two fields, a pulse and a target', (
      t,
    ) async {
      await openAdd(t);
      expect(find.byKey(const Key('vitals-secondary')), findsOneWidget);
      expect(find.byKey(const Key('vitals-pulse')), findsOneWidget);
      expect(textOf(t, 'vitals-target'), 'Target: <120/80');

      await t.tap(find.byKey(const Key('vitals-type-weight')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('vitals-secondary')), findsNothing);
      expect(find.byKey(const Key('vitals-pulse')), findsNothing);
      expect(
        find.byKey(const Key('vitals-target')),
        findsNothing,
        reason: 'no "Personal goal" target exists',
      );
    });

    testWidgets('typing shows how the value compares', (t) async {
      await openAdd(t, type: VitalType.heartRate);
      await t.enterText(find.byKey(const Key('vitals-primary')), '72');
      await t.pump();
      expect(textOf(t, 'vitals-status'), 'Normal');
      await t.enterText(find.byKey(const Key('vitals-primary')), '130');
      await t.pump();
      expect(textOf(t, 'vitals-status'), 'Review');
    });

    testWidgets('the last real reading is shown', (t) async {
      await openAdd(
        t,
        latest: reading(
          VitalKind.bloodPressure,
          124,
          value2: 80,
          daysAgo: 1,
          hour: 21,
        ),
      );
      expect(
        textOf(t, 'vitals-last'),
        startsWith('Last: 124/80 mmHg (Yesterday'),
      );
    });

    testWidgets('an empty save says so and saves nothing', (t) async {
      final saved = await openAdd(t);
      await t.tap(find.byKey(const Key('vitals-save')));
      await t.pump();
      expect(find.text('Please enter a value.'), findsOneWidget);
      expect(saved, isEmpty);
    });

    testWidgets('a valid save writes the reading and returns the result', (
      t,
    ) async {
      final results = <Object?>[];
      final saved = await openAdd(t, results: results);
      await t.enterText(find.byKey(const Key('vitals-primary')), '118');
      await t.enterText(find.byKey(const Key('vitals-secondary')), '76');
      await t.enterText(find.byKey(const Key('vitals-pulse')), '66');
      await t.tap(find.byKey(const Key('vitals-save')));
      await t.pumpAndSettle();

      expect(saved, hasLength(1));
      expect(saved.single.kind, VitalKind.bloodPressure);
      expect(saved.single.value, 118);
      expect(saved.single.value2, 76);
      expect(saved.single.pulse, 66);
      final result = results.single as AddVitalsEntryResult;
      expect(result.primaryValue, 118);
      expect(result.pulse, 66);
      expect(find.byKey(const Key('open')), findsOneWidget);
    });

    testWidgets('a refused save says so in plain words; the screen stays', (
      t,
    ) async {
      await openAdd(
        t,
        type: VitalType.heartRate,
        saveError: AppException.permission('no'),
      );
      await t.enterText(find.byKey(const Key('vitals-primary')), '72');
      await t.tap(find.byType(FilledButton));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('permission'), findsOneWidget);
      expect(find.byKey(const Key('vitals-save')), findsOneWidget);
    });

    testWidgets('no profile selected: it says so', (t) async {
      final saved = await openAdd(t, profileId: null, type: VitalType.weight);
      await t.enterText(find.byKey(const Key('vitals-primary')), '70');
      await t.tap(find.byKey(const Key('vitals-save')));
      await t.pump();
      expect(
        find.text('No profile is selected. Please go back and try again.'),
        findsOneWidget,
      );
      expect(saved, isEmpty);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final screen in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        final label = '$code ${screen.width.toInt()}x${screen.height.toInt()}';

        testWidgets('list $label', (t) async {
          await openList(
            t,
            locale: Locale(code),
            screen: screen,
            data: {
              VitalKind.bloodPressure: [
                reading(VitalKind.bloodPressure, 126, value2: 82),
              ],
              VitalKind.glucose: [reading(VitalKind.glucose, 95)],
              VitalKind.weight: [
                reading(VitalKind.weight, 72.0),
                reading(VitalKind.weight, 72.6, daysAgo: 1),
              ],
              VitalKind.heartRate: [
                reading(VitalKind.heartRate, 70, daysAgo: 3),
              ],
            },
          );
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.vitalsListTitle), findsOneWidget);
          expect(find.text(l10n.vitalsListTracked(4)), findsOneWidget);
          expect(find.text(l10n.vitalsListHint), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Vitals List'), findsNothing);
            expect(find.text('Heart Rate'), findsNothing);
          }
          expect(t.takeException(), isNull);
        });

        testWidgets('log $label', (t) async {
          size(t, screen);
          await t.pumpWidget(
            host(
              AddVitalsEntryScreen(
                userName: 'Mom',
                profileId: 'p1',
                loadLatest: (m, k) async =>
                    reading(VitalKind.bloodPressure, 120, value2: 80),
              ),
              locale: Locale(code),
            ),
          );
          await t.pumpAndSettle();
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.vitalsAddTitle), findsOneWidget);
          expect(find.text(l10n.vitalsAddSave), findsOneWidget);
          expect(find.text(l10n.vitalsAddTimeNote), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Log Vitals'), findsNothing);
            expect(find.text('Save Entry'), findsNothing);
          }
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
