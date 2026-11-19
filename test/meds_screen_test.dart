import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/meds/meds_list_filter.dart';
import 'package:med_remind_app/features/meds/meds_screen.dart';
import 'package:med_remind_app/features/meds/meds_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    MedsScreen screen(FakeMeds src, {String profileId = 'p'}) =>
        MedsScreen(source: src, profileId: profileId);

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
      await show(t, MedsScreen(source: src, profileId: 'p'));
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
      await show(t, MedsScreen(source: src));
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
      await show(t, MedsScreen(source: src));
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
      await show(t, MedsScreen(source: src, profileId: 'fixed'));
      await ProfileController.instance.syncFromBackend(
        memberId: 'p9',
        displayName: 'Other',
      );
      await t.pump();
      expect(src.watchedActive, ['fixed']);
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
          MedsScreen(source: src(), profileId: 'p'),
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
          MedsScreen(source: src(), profileId: 'p'),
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
          MedsScreen(source: src(), profileId: 'p'),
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
}
