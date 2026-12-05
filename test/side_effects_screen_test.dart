import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/meds/side_effects_data.dart';
import 'package:med_remind_app/features/meds/side_effects_labels.dart';
import 'package:med_remind_app/features/meds/side_effects_screen.dart';
import 'package:med_remind_app/features/meds/side_effects_source.dart';
import 'package:med_remind_app/features/reports/report_preview_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSideEffects implements SideEffectsSource {
  FakeSideEffects([Map<String, List<SideEffectEntry>>? byProfile])
    : byProfile = byProfile ?? {};

  final Map<String, List<SideEffectEntry>> byProfile;
  final loaded = <String>[];
  Object? error;
  bool never = false;

  @override
  Future<List<SideEffectEntry>> load(String profileId) async {
    loaded.add(profileId);
    if (never) await Completer<void>().future;
    if (error != null) throw error!;
    return byProfile[profileId] ?? const [];
  }

  @override
  Future<void> delete(String profileId, String id) async {}

  @override
  Future<void> updateNote(String profileId, String id, String? note) async {}
}

SideEffectEntry entry(
  String id,
  String symptom, {
  int severity = 3,
  DateTime? at,
  String med = 'Metformin 500mg',
  String? note,
}) {
  final parts = med.split(' ');
  return SideEffectEntry(
    id: id,
    symptom: symptom,
    medicationName: med.isEmpty ? '' : parts.first,
    medicationStrength: parts.length > 1 ? parts.sublist(1).join(' ') : '',
    severity: severity,
    recordedAt: at ?? DateTime.now(),
    note: note,
  );
}

Future<void> show(
  WidgetTester t,
  Widget screen, {
  double w = 390,
  double h = 844,
  Locale? locale,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('which profile', () {
    testWidgets('the one it is given', (t) async {
      final src = FakeSideEffects({
        'p1': [entry('a', 'Nausea')],
        'p2': [entry('b', 'Headache')],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p2'));
      expect(src.loaded, ['p2']);
      expect(find.text('Headache'), findsOneWidget);
      expect(find.text('Nausea'), findsNothing);
    });

    testWidgets('the selected profile when none is given', (t) async {
      await ProfileController.instance.selectProfile(
        memberId: 'kid',
        displayName: 'Kid',
      );
      final src = FakeSideEffects({
        'kid': [entry('a', 'Dizziness')],
      });
      await show(t, SideEffectsScreen(source: src));
      expect(src.loaded, ['kid']);
      expect(find.text('Dizziness'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('loading: skeleton, not a spinner', (t) async {
      final src = FakeSideEffects()..never = true;
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('empty', (t) async {
      await show(
        t,
        SideEffectsScreen(source: FakeSideEffects(), profileId: 'p'),
      );
      expect(find.text('No side effects recorded'), findsOneWidget);
      expect(find.text('0 entries this month'), findsOneWidget);
    });

    testWidgets('a failure is shown with Try again, not swallowed', (t) async {
      final src = FakeSideEffects()
        ..error = const AppException.network('offline');
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('No side effects recorded'), findsNothing);
    });

    testWidgets('Try again loads again', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea')],
      })..error = const AppException.network('offline');
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      src.error = null;
      await t.tap(find.text('Try again'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Nausea'), findsOneWidget);
      expect(src.loaded.length, 2);
    });

    testWidgets('no profile: Try again, no crash', (t) async {
      final src = FakeSideEffects();
      await show(t, SideEffectsScreen(source: src, profileId: ''));
      expect(src.loaded, isEmpty);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('cards', () {
    testWidgets('wording, severity and medicine line', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea', severity: 4)],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      expect(find.text('Severe (4/5)'), findsOneWidget);
      expect(find.text('Metformin 500mg'), findsOneWidget);
      expect(find.text('1 entry this month'), findsOneWidget);
    });

    testWidgets('no linked medicine says so', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea', med: '')],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      expect(find.text('No medication linked'), findsOneWidget);
    });

    testWidgets('today, yesterday and older dates', (t) async {
      final now = DateTime.now();
      final src = FakeSideEffects({
        'p': [
          entry(
            'a',
            'Today one',
            at: DateTime(now.year, now.month, now.day, 9, 41),
          ),
          entry(
            'b',
            'Yesterday one',
            at: now.subtract(const Duration(days: 1)),
          ),
          entry('c', 'Old one', at: DateTime(2025, 3, 3, 8)),
        ],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      expect(find.textContaining('Today, '), findsOneWidget);
      expect(find.textContaining('Yesterday, '), findsOneWidget);
      expect(find.text('Mon, Mar 3'), findsOneWidget);
    });
  });

  group('no more coming soon', () {
    testWidgets('tapping a card opens its details', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea', note: 'after breakfast')],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      await t.tap(find.text('Nausea'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('side-effect-details')), findsOneWidget);
      expect(find.text('after breakfast'), findsOneWidget);
      expect(find.text('Medication'), findsOneWidget);
      expect(find.textContaining('coming soon'), findsNothing);
    });

    testWidgets('an entry without a note says so', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea')],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      await t.tap(find.text('Nausea'));
      await t.pumpAndSettle();
      expect(find.text('No note'), findsOneWidget);
    });

    testWidgets('Export opens the report builder', (t) async {
      final src = FakeSideEffects({
        'p': [entry('a', 'Nausea')],
      });
      await show(t, SideEffectsScreen(source: src, profileId: 'p'));
      await t.ensureVisible(find.text('Export'));
      await t.tap(find.text('Export'));
      await t.pumpAndSettle();
      expect(find.byType(ReportPreviewScreen), findsOneWidget);
      expect(find.textContaining('coming soon'), findsNothing);
    });
  });

  group('text in 5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          final src = FakeSideEffects({
            'p': [entry('a', 'Nausea', severity: 5, note: 'x')],
          });
          await show(
            t,
            SideEffectsScreen(source: src, profileId: 'p'),
            w: size.width,
            h: size.height,
            locale: Locale(code),
          );
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.textContaining('entries'), findsNothing);
            expect(find.text('Export'), findsNothing);
            expect(find.text('Severity'), findsNothing);
            expect(find.text('Tap an entry to see its details'), findsNothing);
          }
          await t.tap(find.text('Nausea'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  test('severity labels are translated', () async {
    final es = await AppLocalizations.delegate.load(const Locale('es'));
    expect(
      SideEffectLabels.severity(es, entry('a', 'x', severity: 3)),
      'Moderado (3/5)',
    );
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(
      SideEffectLabels.severity(fr, entry('a', 'x', severity: 1)),
      'Léger (1/5)',
    );
  });
}
