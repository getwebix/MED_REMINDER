import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/calendar/calendar_data.dart';
import 'package:med_remind_app/features/calendar/missed_dose_reason_modal.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/dose.dart';

const item = DoseHistoryItem(
  id: 'd1',
  medicineName: 'Metformin',
  strength: '',
  subtitle: '1 tablet',
  time: '8:00 AM',
  status: DoseHistoryStatus.missed,
  medicineType: MedicineType.tablet,
);

class Harness {
  MissedDoseReasonResult? result;
  bool closed = false;
}

Future<Harness> open(
  WidgetTester t, {
  Locale? locale,
  MissedDoseReason? initial,
  double w = 390,
  double h = 844,
}) async {
  final harness = Harness();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('open'),
              onPressed: () async {
                harness.result = await showMissedDoseReasonModal(
                  context,
                  dose: item,
                  doseDate: DateTime(2026, 11, 20),
                  initialReason: initial,
                );
                harness.closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
  return harness;
}

void main() {
  group('choosing and saving', () {
    testWidgets('nothing chosen: says so and stays open', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pump();
      expect(find.text('Please select a reason or choose Other.'), findsOne);
      expect(h.closed, isFalse);
    });

    testWidgets('a plain reason returns only its code', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-forgot')));
      await t.pump();
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.forgot);
      expect(h.result!.storedText, isNull);
    });

    testWidgets('side effect with a note stores the note', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-sideEffect')));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('missed-reason-note')),
        ' felt sick ',
      );
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.sideEffect);
      expect(h.result!.storedText, 'felt sick');
    });

    testWidgets('ran out returns its own code', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-ranOut')));
      await t.pump();
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.ranOut);
    });

    testWidgets('Other needs text', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-other')));
      await t.pump();
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pump();
      expect(find.text('Please type the reason.'), findsOneWidget);
      expect(h.closed, isFalse);
    });

    testWidgets('Other with text and a note: both are stored', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-other')));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('missed-reason-other')).last,
        'Travelling',
      );
      await t.enterText(find.byKey(const Key('missed-reason-note')), 'no bag');
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.other);
      expect(h.result!.storedText, 'Travelling — no bag');
    });

    testWidgets('the typed reason goes away when another is chosen', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-other')));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('missed-reason-other')).last,
        'Travelling',
      );
      await t.tap(find.byKey(const Key('missed-reason-forgot')));
      await t.pump();
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.forgot);
      expect(h.result!.storedText, isNull);
    });

    testWidgets('the problem message goes away once it is fixed', (t) async {
      await open(t);
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pump();
      expect(find.byKey(const Key('missed-reason-problem')), findsOneWidget);
      await t.tap(find.byKey(const Key('missed-reason-forgot')));
      await t.pump();
      expect(find.byKey(const Key('missed-reason-problem')), findsNothing);
    });

    testWidgets('the saved reason is pre-selected when it is changed', (
      t,
    ) async {
      final h = await open(t, initial: MissedDoseReason.ranOut);
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.reason, MissedDoseReason.ranOut);
    });

    testWidgets('texts are limited to what the rules allow', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-other')));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('missed-reason-other')).last,
        'a' * 200,
      );
      await t.enterText(find.byKey(const Key('missed-reason-note')), 'b' * 500);
      await t.tap(find.byKey(const Key('missed-reason-save')));
      await t.pumpAndSettle();
      expect(h.result!.otherText!.length, missedReasonMaxOther);
      expect(h.result!.note!.length, missedReasonMaxNote);
      // 100 + " — " + 300 is inside the 500 the rules allow.
      expect(h.result!.storedText!.length, lessThanOrEqualTo(500));
    });
  });

  group('leaving without saving', () {
    testWidgets('Skip for now: nothing', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-forgot')));
      await t.tap(find.byKey(const Key('missed-reason-skip')));
      await t.pumpAndSettle();
      expect(h.closed, isTrue);
      expect(h.result, isNull);
    });

    testWidgets('the close button: nothing', (t) async {
      final h = await open(t);
      await t.tap(find.byKey(const Key('missed-reason-close')));
      await t.pumpAndSettle();
      expect(h.closed, isTrue);
      expect(h.result, isNull);
    });

    testWidgets('tapping outside: nothing', (t) async {
      final h = await open(t);
      await t.tapAt(const Offset(2, 2));
      await t.pumpAndSettle();
      expect(h.closed, isTrue);
      expect(h.result, isNull);
    });
  });

  group('what it says', () {
    testWidgets('no refill promise that does nothing', (t) async {
      await open(t);
      expect(find.textContaining('refill'), findsNothing);
      expect(find.textContaining('Running low'), findsNothing);
    });

    testWidgets('the date is formatted for the language', (t) async {
      await open(t);
      expect(find.textContaining('Nov 20, 2026'), findsOneWidget);
    });

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: translated, no English', (t) async {
        await open(t, locale: Locale(code));
        for (final english in [
          'Missed Dose',
          'Why was this dose missed?',
          'Forgot',
          'Side effect',
          'Ran out',
          'Other',
          'Save Reason',
          'Skip for now',
          'Additional notes (optional)',
        ]) {
          expect(find.text(english), findsNothing, reason: english);
        }
      });
    }

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(768, 1024),
      ]) {
        testWidgets(
          '$code ${size.width.toInt()}x${size.height.toInt()}: no overflow',
          (t) async {
            await open(t, locale: Locale(code), w: size.width, h: size.height);
            await t.tap(find.byKey(const Key('missed-reason-other')));
            await t.pump();
            await t.tap(find.byKey(const Key('missed-reason-save')));
            await t.pump();
            expect(t.takeException(), isNull);
          },
        );
      }
    }
  });

  group('MissedDoseReasonResult', () {
    test('describe: the typed words for Other, the name otherwise', () async {
      final es = await AppLocalizations.delegate.load(const Locale('es'));
      expect(
        const MissedDoseReasonResult(
          reason: MissedDoseReason.other,
          otherText: 'Viaje',
        ).describe(es),
        'Viaje',
      );
      expect(
        const MissedDoseReasonResult(reason: MissedDoseReason.forgot)
            .describe(es),
        'Olvido',
      );
    });

    test('storedText is null with nothing typed', () {
      expect(
        const MissedDoseReasonResult(reason: MissedDoseReason.ranOut)
            .storedText,
        isNull,
      );
    });
  });
}
