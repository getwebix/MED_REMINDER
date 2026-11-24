import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/features/home/notifications_inbox_screen.dart';
import 'package:med_remind_app/features/meds/medication_detail_screen.dart';
import 'package:med_remind_app/features/meds/meds_list_filter.dart';
import 'package:med_remind_app/features/meds/meds_screen.dart';
import 'package:med_remind_app/features/meds/meds_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final _date = DateTime(2026, 11, 19);

Medication med(
  String id,
  String name, {
  String? strength,
  String? form,
  MedicationStatus status = MedicationStatus.active,
}) {
  return Medication(
    id: id,
    profileId: 'p',
    name: name,
    strength: strength,
    form: form,
    status: status,
    schedule: Schedule(
      type: ScheduleType.daily,
      times: const ['08:00'],
      startDate: _date,
    ),
    createdAt: _date,
    createdBy: 'u',
    updatedAt: _date,
    updatedBy: 'u',
  );
}

class FakeMeds implements MedsSource {
  FakeMeds({
    Map<String, List<Medication>>? active,
    Map<String, List<Medication>>? archived,
  }) : active = active ?? {},
       archived = archived ?? {};

  final Map<String, List<Medication>> active;
  final Map<String, List<Medication>> archived;
  Object? activeError;
  Object? zoneError;
  Object? archiveError;
  final archived_ = <String>[];
  bool never = false;
  final watchedActive = <String>[];
  final watchedArchived = <String>[];

  @override
  Stream<List<Medication>> watchActive(String profileId) async* {
    watchedActive.add(profileId);
    if (never) {
      await Completer<void>().future;
    }
    if (activeError != null) throw activeError!;
    yield active[profileId] ?? const [];
  }

  @override
  Stream<List<Medication>> watchArchived(String profileId) async* {
    watchedArchived.add(profileId);
    yield archived[profileId] ?? const [];
  }

  @override
  Future<void> archive({
    required String profileId,
    required String medicationId,
    required String reason,
  }) async {
    if (archiveError != null) throw archiveError!;
    archived_.add('$medicationId|$reason');
  }

  @override
  Future<tz.Location> zoneOf(String profileId) async {
    if (zoneError != null) throw zoneError!;
    return machineZone();
  }
}

/// A zone with the same offset as the machine running the test, so wall-clock
/// 08:00 of the profile is 08:00 on the "phone" whatever zone that is.
tz.Location machineZone() {
  final offset = DateTime(2026, 11, 19, 8).timeZoneOffset;
  return tz.Location('machine', [-8640000000000000], [0], [
    tz.TimeZone(offset, isDst: false, abbreviation: 'M'),
  ]);
}

class FakeStock implements InventorySource {
  FakeStock([this.items = const []]);
  List<InventoryItem> items;
  Object? error;

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    if (error != null) throw error!;
    yield items;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) async {}
}

InventoryItem stockOf(
  String id, {
  int remaining = 20,
  double perDay = 2,
  bool known = true,
}) {
  return InventoryItem(
    id: id,
    medicationId: id,
    medicineName: 'x',
    strength: '',
    medicineType: MedicineType.tablet,
    remainingQuantity: remaining,
    packageQuantity: 60,
    unitsPerDay: perDay,
    unitLabel: 'tablet',
    countKnown: known,
  );
}

/// The text of every Text that contains [part], with every kind of space
/// (the time formatter may use a narrow no-break space) turned into a plain one.
List<String> textsWith(WidgetTester t, String part) {
  return t
      .widgetList<Text>(find.byType(Text))
      .map((w) => (w.data ?? w.textSpan?.toPlainText() ?? ''))
      .map((x) => x.replaceAll(RegExp(r'\s'), ' '))
      .where((x) => x.contains(part))
      .toList();
}

Future<void> show(
  WidgetTester t,
  Widget screen, {
  double w = 390,
  double h = 844,
  Locale? locale,
  double textScale = 1.0,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: c!,
      ),
      home: screen,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(tz_data.initializeTimeZones);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // ================================================================ search
  group('MedsListFilter', () {
    final list = [
      med('1', 'Metformin', strength: '500mg'),
      med('2', 'Amlodipine', strength: '5mg'),
      med('3', 'Vitamin D3 Drops', strength: '1000 IU'),
    ];

    test('an empty or blank search keeps everything', () {
      expect(MedsListFilter.apply(list, ''), list);
      expect(MedsListFilter.apply(list, '   '), list);
    });

    test('finds by name in any case', () {
      expect(MedsListFilter.apply(list, 'MET').map((m) => m.id), ['1']);
      expect(MedsListFilter.apply(list, 'amlo').map((m) => m.id), ['2']);
    });

    test('finds by strength', () {
      expect(MedsListFilter.apply(list, '1000').map((m) => m.id), ['3']);
    });

    test('every word must match (name + strength, any order)', () {
      expect(MedsListFilter.apply(list, 'metformin 500').map((m) => m.id), [
        '1',
      ]);
      expect(MedsListFilter.apply(list, '500 metformin').map((m) => m.id), [
        '1',
      ]);
      expect(MedsListFilter.apply(list, 'metformin 1000'), isEmpty);
    });

    test('extra spaces do not matter', () {
      expect(
        MedsListFilter.apply(list, '  vitamin    drops ').map((m) => m.id),
        ['3'],
      );
    });

    test('no match gives an empty list; a missing strength is fine', () {
      expect(MedsListFilter.apply(list, 'zzz'), isEmpty);
      final noStrength = [med('9', 'Plain')];
      expect(MedsListFilter.apply(noStrength, 'plain'), hasLength(1));
      expect(MedsListFilter.apply(noStrength, 'null'), isEmpty);
    });

    test('words splits on any whitespace', () {
      expect(MedsListFilter.words(' a\tb  c\n'), ['a', 'b', 'c']);
      expect(MedsListFilter.words(''), isEmpty);
    });
  });

  // ================================================================ screen
  group('Meds screen', () {
    MedsScreen screen(FakeMeds src, {String profileId = 'p'}) => MedsScreen(
      inventorySource: FakeStock(),
      source: src,
      profileId: profileId,
    );

    testWidgets('shows the medications of the profile, with counts', (t) async {
      final src = FakeMeds(
        active: {
          'p': [
            med('1', 'Metformin', strength: '500mg', form: 'Tablet'),
            med('2', 'Aspirin'),
          ],
        },
        archived: {
          'p': [med('3', 'Old one', status: MedicationStatus.archived)],
        },
      );
      await show(t, screen(src));
      expect(find.textContaining('Metformin'), findsOneWidget);
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(find.textContaining('Old one'), findsNothing);
      expect(find.text('Active (2)'), findsOneWidget);
      expect(find.text('Archived (1)'), findsOneWidget);
      expect(find.textContaining('2 active'), findsOneWidget);
    });

    testWidgets('each card has the photo of its kind', (t) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'A', form: 'Tablet'), med('2', 'B', form: 'Capsule')],
        },
      );
      await show(t, screen(src));
      expect(find.byKey(const Key('medicine-photo')), findsNWidgets(2));
    });

    testWidgets('the Archived tab shows the archived list', (t) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'Metformin')],
        },
        archived: {
          'p': [med('3', 'Old one', status: MedicationStatus.archived)],
        },
      );
      await show(t, screen(src));
      await t.tap(find.text('Archived (1)'));
      await t.pump();
      expect(find.textContaining('Old one'), findsOneWidget);
      expect(find.textContaining('Metformin'), findsNothing);
    });

    testWidgets('no medications: says so (active and archived)', (t) async {
      await show(t, screen(FakeMeds()));
      expect(find.text('Active (0)'), findsOneWidget);
      // The empty text is the app's own translated one, not blank.
      expect(find.byIcon(Icons.medication_outlined), findsOneWidget);
      await t.tap(find.text('Archived (0)'));
      await t.pump();
      expect(find.byIcon(Icons.medication_outlined), findsOneWidget);
    });

    testWidgets('search narrows the list, the X clears it', (t) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'Metformin', strength: '500mg'), med('2', 'Aspirin')],
        },
      );
      await show(t, screen(src));
      await t.enterText(find.byType(TextField), 'metformin 500');
      await t.pump();
      expect(find.textContaining('Metformin'), findsWidgets);
      expect(find.textContaining('Aspirin'), findsNothing);

      await t.tap(find.byIcon(Icons.close_rounded));
      await t.pump();
      expect(find.textContaining('Aspirin'), findsOneWidget);
    });

    testWidgets('search with no match shows the empty state', (t) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'Metformin')],
        },
      );
      await show(t, screen(src));
      await t.enterText(find.byType(TextField), 'zzz');
      await t.pump();
      expect(find.textContaining('Metformin'), findsNothing);
      expect(find.byIcon(Icons.medication_outlined), findsOneWidget);
    });

    testWidgets('a search with no match says so, not "no medicines"', (
      t,
    ) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'Metformin')],
        },
      );
      await show(t, screen(src));
      await t.enterText(find.byType(TextField), 'zzz');
      await t.pump();
      expect(find.text('No medicines match your search.'), findsOneWidget);
    });

    testWidgets('with nothing saved the empty text is the plain one', (
      t,
    ) async {
      await show(t, screen(FakeMeds()));
      expect(find.text('No medicines match your search.'), findsNothing);
    });

    testWidgets('while loading it shows a skeleton, not an empty list', (
      t,
    ) async {
      final src = FakeMeds(
        active: {
          'p': [med('1', 'Metformin')],
        },
      )..never = true;
      await show(t, screen(src));
      expect(find.byIcon(Icons.medication_outlined), findsNothing);
      expect(find.textContaining('Metformin'), findsNothing);
    });

    testWidgets('a failed read shows Try again, and retry reads again', (
      t,
    ) async {
      final src =
          FakeMeds(
              active: {
                'p': [med('1', 'Metformin')],
              },
            )
            ..activeError = const AppException(
              type: AppExceptionType.network,
              message: 'raw developer text',
            );
      await show(t, screen(src));
      expect(find.byKey(const Key('meds-retry')), findsOneWidget);
      expect(find.textContaining('raw developer'), findsNothing);

      src.activeError = null;
      await t.tap(find.byKey(const Key('meds-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.watchedActive, ['p', 'p']);
      expect(find.textContaining('Metformin'), findsOneWidget);
    });

    testWidgets('no profile: Try again screen, and "+" explains', (t) async {
      await show(t, screen(FakeMeds(), profileId: ''));
      expect(find.byKey(const Key('meds-retry')), findsOneWidget);

      await t.tap(find.byIcon(Icons.add).first);
      await t.pump();
      expect(
        find.text('No profile found. Please sign in again.'),
        findsOneWidget,
      );
    });

    testWidgets('a medicine added later appears by itself (live list)', (
      t,
    ) async {
      final controller = StreamController<List<Medication>>();
      final src = _LiveMeds(controller.stream);
      await show(
        t,
        MedsScreen(inventorySource: FakeStock(), source: src, profileId: 'p'),
      );
      controller.add([med('1', 'Metformin')]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      expect(find.textContaining('Metformin'), findsOneWidget);
      controller.add([med('1', 'Metformin'), med('2', 'Aspirin')]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(find.text('Active (2)'), findsOneWidget);
      await controller.close();
    });
  });

  // ================================================================ profile
  group('Meds screen follows the selected profile', () {
    testWidgets('a different profile reads that profile\'s medicines', (
      t,
    ) async {
      await ProfileController.instance.syncFromBackend(
        memberId: 'p1',
        displayName: 'First',
      );
      final src = FakeMeds(
        active: {
          'p1': [med('1', 'Metformin')],
          'p2': [med('2', 'Aspirin')],
        },
      );
      await show(t, MedsScreen(inventorySource: FakeStock(), source: src));
      expect(src.watchedActive, ['p1']);
      expect(find.textContaining('Metformin'), findsOneWidget);

      await ProfileController.instance.syncFromBackend(
        memberId: 'p2',
        displayName: 'Second',
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));

      expect(src.watchedActive, ['p1', 'p2']);
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(
        find.textContaining('Metformin'),
        findsNothing,
        reason: 'the other profile\'s medicines must not stay on screen',
      );
    });

    testWidgets('a new name for the SAME profile does not read again', (
      t,
    ) async {
      await ProfileController.instance.syncFromBackend(
        memberId: 'p1',
        displayName: 'First',
      );
      final src = FakeMeds(
        active: {
          'p1': [med('1', 'Metformin')],
        },
      );
      await show(t, MedsScreen(inventorySource: FakeStock(), source: src));
      expect(src.watchedActive, ['p1']);

      await ProfileController.instance.syncFromBackend(
        memberId: 'p1',
        displayName: 'First Renamed',
      );
      await t.pump();
      expect(src.watchedActive, ['p1'], reason: 'no second read');
      expect(find.textContaining('First Renamed'), findsOneWidget);
    });

    testWidgets('a fixed profile ignores changes of the selection', (t) async {
      await ProfileController.instance.syncFromBackend(
        memberId: 'p1',
        displayName: 'First',
      );
      final src = FakeMeds(
        active: {
          'fixed': [med('1', 'Metformin')],
        },
      );
      await show(
        t,
        MedsScreen(
          inventorySource: FakeStock(),
          source: src,
          profileId: 'fixed',
        ),
      );
      await ProfileController.instance.syncFromBackend(
        memberId: 'p9',
        displayName: 'Other',
      );
      await t.pump();
      expect(src.watchedActive, ['fixed']);
    });
  });

  // ================================================================ card
  group('Card shows only what is known', () {
    // 2026-11-19 is a Thursday. Times are the phone's local time, and the
    // fake profile zone has the same offset as the phone.
    DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 19, h, m);

    Medication dailyAt8({
      String id = '1',
      ScheduleType type = ScheduleType.daily,
      List<int> weekdays = const [],
      DateTime? end,
      DateTime? start,
    }) {
      return Medication(
        id: id,
        profileId: 'p',
        name: 'Metformin',
        form: 'Tablet',
        schedule: Schedule(
          type: type,
          times: const ['08:00'],
          weekdays: weekdays,
          startDate: start ?? DateTime(2026, 1, 1),
          endDate: end,
        ),
        createdAt: _date,
        createdBy: 'u',
        updatedAt: _date,
        updatedBy: 'u',
      );
    }

    Future<void> open(
      WidgetTester t,
      List<Medication> meds, {
      DateTime? now,
      FakeStock? stock,
      FakeMeds? source,
      DateTime Function()? clock,
    }) async {
      final src = source ?? FakeMeds(active: {'p': meds});
      await show(
        t,
        MedsScreen(
          source: src,
          inventorySource: stock ?? FakeStock(),
          profileId: 'p',
          clock: clock ?? () => now ?? at(6),
        ),
      );
      await t.pump(const Duration(milliseconds: 50));
    }

    testWidgets('next dose later today', (t) async {
      await open(t, [dailyAt8()], now: at(6));
      expect(textsWith(t, 'Next:'), ['Next: 8:00 AM']);
      expect(textsWith(t, '—'), isEmpty);
    });

    testWidgets('after the last dose of the day: tomorrow', (t) async {
      await open(t, [dailyAt8()], now: at(9));
      expect(textsWith(t, 'Next:'), ['Next: Tomorrow, 8:00 AM']);
    });

    testWidgets('a later day shows the weekday', (t) async {
      await open(t, [
        dailyAt8(type: ScheduleType.weekdays, weekdays: [1]),
      ], now: at(9));
      expect(textsWith(t, 'Next:'), ['Next: Mon, 8:00 AM']);
    });

    testWidgets('the next dose moves on by itself as time passes', (t) async {
      var now = at(7, 59);
      await open(t, [dailyAt8()], clock: () => now);
      expect(textsWith(t, 'Next:'), ['Next: 8:00 AM']);

      now = at(8, 30);
      await t.pump(const Duration(minutes: 1));
      expect(textsWith(t, 'Next:'), ['Next: Tomorrow, 8:00 AM']);
    });

    testWidgets('as-needed: no next-dose line at all', (t) async {
      await open(t, [dailyAt8(type: ScheduleType.prn)]);
      expect(find.textContaining('Next:'), findsNothing);
    });

    testWidgets('a medicine that has finished: no next dose', (t) async {
      await open(t, [dailyAt8(end: DateTime(2026, 11, 1))]);
      expect(find.textContaining('Next:'), findsNothing);
    });

    testWidgets('archived medicines show no next dose', (t) async {
      final src = FakeMeds(
        active: {
          'p': [dailyAt8()],
        },
        archived: {
          'p': [dailyAt8(id: '9')],
        },
      );
      await open(t, const [], source: src);
      await t.tap(find.text('Archived (1)'));
      await t.pump();
      expect(find.textContaining('Next:'), findsNothing);
    });

    testWidgets('days of supply left, from the stock', (t) async {
      await open(t, [
        dailyAt8(),
      ], stock: FakeStock([stockOf('1', remaining: 40)]));
      expect(find.text('20 days left'), findsOneWidget);
      expect(find.text('LOW STOCK'), findsNothing);
    });

    testWidgets('low stock comes from the real stock', (t) async {
      await open(t, [
        dailyAt8(),
      ], stock: FakeStock([stockOf('1', remaining: 6)]));
      expect(find.text('LOW STOCK'), findsOneWidget);
      expect(find.text('3 days left'), findsOneWidget);
    });

    testWidgets('the Inventory tile counts the low ones', (t) async {
      await open(
        t,
        [dailyAt8(id: '1'), dailyAt8(id: '2')],
        stock: FakeStock([
          stockOf('1', remaining: 6),
          stockOf('2', remaining: 100),
        ]),
      );
      expect(find.text('1 LOW'), findsOneWidget);
    });

    testWidgets('a count that was never set: no supply line, no low badge', (
      t,
    ) async {
      await open(t, [
        dailyAt8(),
      ], stock: FakeStock([stockOf('1', remaining: 0, known: false)]));
      expect(find.text('LOW STOCK'), findsNothing);
      expect(find.textContaining('days left'), findsNothing);
      expect(find.textContaining('LOW'), findsNothing);
    });

    testWidgets('no stock at all: no supply line, no low badge', (t) async {
      await open(t, [dailyAt8()]);
      expect(find.textContaining('days left'), findsNothing);
      expect(find.text('LOW STOCK'), findsNothing);
    });

    testWidgets('a course shows its day and its end', (t) async {
      // 10-day course Nov 16 .. Nov 25; Nov 19 is day 4.
      await open(t, [
        dailyAt8(start: DateTime(2026, 11, 16), end: DateTime(2026, 11, 25)),
      ]);
      expect(find.text('Day 4 of 10'), findsOneWidget);
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.textContaining('Ends Nov 25, 2026'), findsOneWidget);
    });

    testWidgets('if the zone cannot be read the cards still list, no next', (
      t,
    ) async {
      final src = FakeMeds(
        active: {
          'p': [dailyAt8()],
        },
      )..zoneError = StateError('offline');
      await open(t, const [], source: src);
      expect(find.textContaining('Metformin'), findsOneWidget);
      expect(find.textContaining('Next:'), findsNothing);
    });

    testWidgets('if the stock cannot be read the cards still list', (t) async {
      await open(t, [
        dailyAt8(),
      ], stock: FakeStock()..error = StateError('denied'));
      expect(find.textContaining('Metformin'), findsOneWidget);
      expect(find.textContaining('days left'), findsNothing);
      expect(t.takeException(), isNull);
    });
  });

  // ================================================================ header
  group('Header and search controls', () {
    Medication med({
      ScheduleType type = ScheduleType.daily,
      List<String> times = const ['08:00', '21:00'],
    }) {
      return Medication(
        id: '1',
        profileId: 'p',
        name: 'Metformin',
        form: 'Tablet',
        schedule: Schedule(
          type: type,
          times: times,
          weekdays: const [1],
          startDate: DateTime(2026, 1, 1),
        ),
        createdAt: _date,
        createdBy: 'u',
        updatedAt: _date,
        updatedBy: 'u',
      );
    }

    Future<void> open(
      WidgetTester t,
      List<Medication> meds, {
      FakeStock? stock,
      Locale? locale,
      Future<int> Function(String)? unseen,
    }) async {
      await show(
        t,
        MedsScreen(
          source: FakeMeds(active: {'p': meds}),
          inventorySource: stock ?? FakeStock(),
          profileId: 'p',
          clock: () => DateTime(2026, 11, 19, 6),
          unseenNotifications: unseen ?? (_) async => 0,
        ),
        locale: locale,
      );
      await t.pump(const Duration(milliseconds: 50));
    }

    testWidgets('there is one add button, not two', (t) async {
      await open(t, [med()]);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('the search box has no do-nothing filter icon', (t) async {
      await open(t, [med()]);
      expect(find.byIcon(Icons.tune_rounded), findsNothing);
    });

    testWidgets('clearing the search has a tooltip and works', (t) async {
      await open(t, [med()]);
      await t.enterText(find.byType(TextField), 'zzz');
      await t.pump();
      expect(find.byTooltip('Clear search'), findsOneWidget);
      await t.tap(find.byKey(const Key('meds-search-clear')));
      await t.pump();
      expect(find.byKey(const Key('meds-search-clear')), findsNothing);
      expect(find.textContaining('Metformin'), findsOneWidget);
    });

    testWidgets('the add button has a tooltip', (t) async {
      await open(t, [med()]);
      expect(find.byTooltip('Add Medication'), findsOneWidget);
    });

    testWidgets('no red dot on the bell when nothing needs attention', (
      t,
    ) async {
      await open(t, [med()]);
      expect(find.byKey(const Key('meds-bell-dot')), findsNothing);
    });

    testWidgets('red dot when there is a new notification', (t) async {
      await open(t, [med()], unseen: (_) async => 2);
      await t.pump();
      expect(find.byKey(const Key('meds-bell-dot')), findsOneWidget);
    });

    testWidgets('low stock alone does not light the dot (already seen)', (
      t,
    ) async {
      await open(
        t,
        [med()],
        stock: FakeStock([stockOf('1', remaining: 6)]),
        unseen: (_) async => 0,
      );
      await t.pump();
      expect(find.byKey(const Key('meds-bell-dot')), findsNothing);
    });

    testWidgets('a failed check keeps the dot off, no crash', (t) async {
      await open(t, [med()], unseen: (_) async => throw StateError('offline'));
      await t.pump();
      expect(find.byKey(const Key('meds-bell-dot')), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('the dot goes away after the list was opened', (t) async {
      var unseen = 3;
      await open(t, [med()], unseen: (_) async => unseen);
      await t.pump();
      expect(find.byKey(const Key('meds-bell-dot')), findsOneWidget);
      await t.tap(find.byKey(const Key('meds-bell')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      unseen = 0; // what the list does when it is looked at
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('meds-bell-dot')), findsNothing);
    });

    testWidgets('the bell opens Notifications', (t) async {
      await open(t, [med()]);
      expect(find.byTooltip('Notifications'), findsOneWidget);
      await t.tap(find.byKey(const Key('meds-bell')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(NotificationsInboxScreen), findsOneWidget);
    });

    testWidgets('the schedule is worded in English', (t) async {
      await open(t, [med()]);
      expect(find.textContaining('2x daily'), findsOneWidget);
      expect(find.textContaining('Daily at'), findsNothing);
    });

    testWidgets('the schedule follows the language', (t) async {
      await open(t, [med()], locale: const Locale('es'));
      expect(find.textContaining('Daily at'), findsNothing);
      expect(find.textContaining('2x'), findsOneWidget);
    });

    testWidgets('as needed and not set', (t) async {
      await open(t, [med(type: ScheduleType.prn)]);
      expect(find.textContaining('As needed'), findsOneWidget);
    });

    testWidgets('no times: says the schedule is not set', (t) async {
      await open(t, [med(times: const [])]);
      expect(find.textContaining('Schedule not set'), findsOneWidget);
    });
  });

  // ================================================================ swipe
  group('Swipe to discontinue follows the reading direction', () {
    Medication med() => Medication(
      id: '1',
      profileId: 'p',
      name: 'Metformin',
      form: 'Tablet',
      schedule: Schedule(
        type: ScheduleType.daily,
        times: const ['08:00'],
        startDate: DateTime(2026, 1, 1),
      ),
      createdAt: _date,
      createdBy: 'u',
      updatedAt: _date,
      updatedBy: 'u',
    );

    Future<double> shiftAfterDrag(
      WidgetTester t,
      Locale locale,
      double dx,
    ) async {
      await show(
        t,
        MedsScreen(
          source: FakeMeds(
            active: {
              'p': [med()],
            },
          ),
          inventorySource: FakeStock(),
          profileId: 'p',
        ),
        locale: locale,
      );
      await t.pump(const Duration(milliseconds: 50));
      final before = t.getTopLeft(find.textContaining('Metformin').first).dx;
      await t.drag(find.textContaining('Metformin').first, Offset(dx, 0));
      await t.pumpAndSettle();
      return t.getTopLeft(find.textContaining('Metformin').first).dx - before;
    }

    testWidgets('English: swipe left opens it', (t) async {
      expect(await shiftAfterDrag(t, const Locale('en'), -150), lessThan(-50));
    });

    testWidgets('English: swipe right does nothing', (t) async {
      expect(await shiftAfterDrag(t, const Locale('en'), 150), 0);
    });

    testWidgets('Arabic: swipe right opens it', (t) async {
      expect(await shiftAfterDrag(t, const Locale('ar'), 150), greaterThan(50));
    });

    testWidgets('Arabic: swipe left does nothing', (t) async {
      expect(await shiftAfterDrag(t, const Locale('ar'), -150), 0);
    });

    testWidgets('screen readers get a Discontinue action', (t) async {
      final h = t.ensureSemantics();
      await show(
        t,
        MedsScreen(
          source: FakeMeds(
            active: {
              'p': [med()],
            },
          ),
          inventorySource: FakeStock(),
          profileId: 'p',
        ),
      );
      await t.pump(const Duration(milliseconds: 50));
      final actions = <String>[];
      for (final e in find.byType(Semantics).evaluate()) {
        final w = e.widget as Semantics;
        for (final k in (w.properties.customSemanticsActions ?? {}).keys) {
          actions.add(k.label ?? '');
        }
      }
      expect(actions, contains('Discontinue'));
      h.dispose();
    });
  });

  // ================================================================ discontinue
  group('Discontinue and opening a medicine', () {
    Medication med() => Medication(
      id: '1',
      profileId: 'p',
      name: 'Metformin',
      form: 'Tablet',
      schedule: Schedule(
        type: ScheduleType.daily,
        times: const ['08:00'],
        startDate: DateTime(2026, 1, 1),
      ),
      createdAt: _date,
      createdBy: 'u',
      updatedAt: _date,
      updatedBy: 'u',
    );

    Future<FakeMeds> open(WidgetTester t, {Object? archiveError}) async {
      final src = FakeMeds(
        active: {
          'p': [med()],
        },
      )..archiveError = archiveError;
      await show(
        t,
        MedsScreen(source: src, inventorySource: FakeStock(), profileId: 'p'),
      );
      await t.pump(const Duration(milliseconds: 50));
      return src;
    }

    Future<void> swipeAndTap(WidgetTester t) async {
      await t.drag(
        find.textContaining('Metformin').first,
        const Offset(-150, 0),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Discontinue'));
      await t.pumpAndSettle();
    }

    testWidgets('tapping a card opens its Detail', (t) async {
      await open(t);
      await t.tap(find.textContaining('Metformin').first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(MedicationDetailScreen), findsOneWidget);
      // Without Firebase the Detail screen shows its retry state; its own
      // behaviour is tested in medication_detail_screen_test.dart.
      while (t.takeException() != null) {}
    });

    testWidgets('tapping an opened card closes it instead of opening it', (
      t,
    ) async {
      await open(t);
      final before = t.getTopLeft(find.textContaining('Metformin').first).dx;
      await t.drag(
        find.textContaining('Metformin').first,
        const Offset(-150, 0),
      );
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.textContaining('Metformin').first).dx,
        lessThan(before - 50),
      );
      await t.tap(find.textContaining('Metformin').first);
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.textContaining('Metformin').first).dx, before);
      expect(find.byType(MedicationDetailScreen), findsNothing);
    });

    testWidgets('a half swipe springs back, a long one stays open', (t) async {
      await open(t);
      final before = t.getTopLeft(find.textContaining('Metformin').first).dx;
      await t.drag(
        find.textContaining('Metformin').first,
        const Offset(-30, 0),
      );
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.textContaining('Metformin').first).dx, before);
      await t.drag(
        find.textContaining('Metformin').first,
        const Offset(-90, 0),
      );
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.textContaining('Metformin').first).dx,
        closeTo(before - 100, 1),
      );
    });

    testWidgets('Discontinue asks first, naming the medicine', (t) async {
      final src = await open(t);
      await swipeAndTap(t);
      expect(find.text('Discontinue Metformin?'), findsOneWidget);
      expect(src.archived_, isEmpty);
    });

    testWidgets('Cancel archives nothing', (t) async {
      final src = await open(t);
      await swipeAndTap(t);
      await t.tap(find.byKey(const Key('discontinue-cancel')));
      await t.pumpAndSettle();
      expect(src.archived_, isEmpty);
      expect(find.text('Discontinue Metformin?'), findsNothing);
    });

    testWidgets('confirming archives it with the default reason', (t) async {
      final src = await open(t);
      await swipeAndTap(t);
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pumpAndSettle();
      expect(src.archived_, ['1|${Medication.discontinuedByUserCode}']);
      expect(find.text('Metformin moved to Archived'), findsOneWidget);
    });

    testWidgets('the typed reason is kept', (t) async {
      final src = await open(t);
      await swipeAndTap(t);
      await t.enterText(
        find.byKey(const Key('discontinue-reason')),
        '  Course done ',
      );
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pumpAndSettle();
      expect(src.archived_, ['1|Course done']);
    });

    testWidgets('a failure is told, not hidden', (t) async {
      await open(t, archiveError: StateError('denied'));
      await swipeAndTap(t);
      await t.tap(find.byKey(const Key('discontinue-confirm')));
      await t.pumpAndSettle();
      expect(
        find.text('Could not discontinue medication. Please try again.'),
        findsOneWidget,
      );
    });
  });

  // ================================================================ sizes
  group('looks fine on every size and language', () {
    FakeMeds src() => FakeMeds(
      active: {
        'p': [
          med(
            '1',
            'Amoxicillin and Clavulanate Potassium tablets',
            strength: '875 mg / 125 mg',
            form: 'Tablet',
          ),
          med('2', 'Vitamin D3', form: 'Drops'),
        ],
      },
      archived: {
        'p': [med('3', 'Old', status: MedicationStatus.archived)],
      },
    );

    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(844, 390),
      const Size(768, 1024),
      const Size(1280, 800),
    ]) {
      testWidgets('no overflow at ${size.width}x${size.height}', (t) async {
        await show(
          t,
          MedsScreen(
            inventorySource: FakeStock(),
            source: src(),
            profileId: 'p',
          ),
          w: size.width,
          h: size.height,
        );
        expect(t.takeException(), isNull);
      });
    }

    for (final scale in [1.3, 2.0]) {
      testWidgets('text x$scale on a small phone', (t) async {
        await show(
          t,
          MedsScreen(
            inventorySource: FakeStock(),
            source: src(),
            profileId: 'p',
          ),
          w: 320,
          h: 568,
          textScale: scale,
        );
        expect(t.takeException(), isNull);
      });
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: no overflow', (t) async {
        await show(
          t,
          MedsScreen(
            inventorySource: FakeStock(),
            source: src(),
            profileId: 'p',
          ),
          w: 320,
          h: 568,
          locale: Locale(code),
          textScale: 1.3,
        );
        expect(t.takeException(), isNull);
      });
    }
  });
}

class _LiveMeds implements MedsSource {
  _LiveMeds(this.stream);
  final Stream<List<Medication>> stream;

  @override
  Stream<List<Medication>> watchActive(String profileId) => stream;

  @override
  Stream<List<Medication>> watchArchived(String profileId) =>
      Stream<List<Medication>>.value(const []);

  @override
  Future<void> archive({
    required String profileId,
    required String medicationId,
    required String reason,
  }) async {}

  @override
  Future<tz.Location> zoneOf(String profileId) async => machineZone();
}
