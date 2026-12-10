import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/add_medication_manual_screen.dart';
import 'package:med_remind_app/features/meds/schedule_picker_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

final schedule = Schedule(
  type: ScheduleType.daily,
  times: const ['08:00', '20:00'],
  startDate: DateTime(2026, 11, 18),
);

String? popped;
bool closed = false;

Future<void> open(
  WidgetTester t, {
  Schedule? initial,
  Future<String> Function(Medication)? onCreate,
  Future<void> Function(String, String, int)? onSetStock,
}) async {
  t.view.physicalSize = const Size(900, 3000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  popped = null;
  closed = false;
  await t.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // A Scaffold at the bottom so a SnackBar can still show after the pop.
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => AddMedicationManualScreen(
                    profileId: 'p1',
                    initialSchedule: initial,
                    uidProvider: () => 'u1',
                    activeMedicineNames: (_) async => const [],
                    allergenNames: (_) async => const [],
                    onCreate: onCreate ?? (_) async => 'med1',
                    onSetStock: onSetStock ?? (_, _, _) async {},
                  ),
                ),
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

Future<void> tapSave(WidgetTester t) async {
  final save = find.byKey(const Key('med-form-save'));
  await t.ensureVisible(save);
  await t.pump();
  await t.tap(save);
}

void main() {
  testWidgets('empty name is refused and nothing is created', (t) async {
    var created = 0;
    await open(
      t,
      initial: schedule,
      onCreate: (_) async {
        created++;
        return 'x';
      },
    );
    await tapSave(t);
    await t.pump();
    expect(find.text('Enter the medicine name.'), findsOneWidget);
    expect(created, 0);
    expect(closed, isFalse);
  });

  testWidgets('no schedule: Continue opens the schedule step first', (t) async {
    var created = 0;
    await open(
      t,
      onCreate: (_) async {
        created++;
        return 'x';
      },
    );
    await t.enterText(find.byType(TextField).first, 'Metformin');
    await tapSave(t);
    await t.pumpAndSettle();
    // "Continue to Schedule": the schedule picker is the next step.
    expect(find.byType(SchedulePickerScreen), findsOneWidget);
    expect(created, 0);
  });

  testWidgets('a name with whitespace only counts as empty', (t) async {
    await open(t, initial: schedule);
    await t.enterText(find.byType(TextField).first, '   ');
    await tapSave(t);
    await t.pump();
    expect(find.text('Enter the medicine name.'), findsOneWidget);
  });

  testWidgets('valid form creates the medicine and returns its id', (t) async {
    Medication? saved;
    await open(
      t,
      initial: schedule,
      onCreate: (m) async {
        saved = m;
        return 'med42';
      },
    );
    await t.enterText(find.byType(TextField).first, '  Metformin ');
    await tapSave(t);
    await t.pumpAndSettle();
    expect(saved, isNotNull);
    expect(saved!.name, 'Metformin', reason: 'trimmed');
    expect(saved!.profileId, 'p1');
    expect(saved!.status, MedicationStatus.active);
    expect(saved!.createdBy, 'u1');
    expect(saved!.updatedBy, 'u1');
    expect(saved!.schedule.times, ['08:00', '20:00']);
    expect(saved!.strength, isNull, reason: 'empty optional fields are null');
    expect(saved!.doseAmount, isNull);
    expect(popped, 'med42');
    expect(closed, isTrue);
  });

  testWidgets('a failing save shows an error, stays, and can retry', (t) async {
    var calls = 0;
    await open(
      t,
      initial: schedule,
      onCreate: (_) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return 'med1';
      },
    );
    await t.enterText(find.byType(TextField).first, 'Aspirin');
    await tapSave(t);
    await t.pumpAndSettle();
    expect(closed, isFalse);
    expect(
      find.text('Save medicine'),
      findsOneWidget,
      reason: 'spinner is gone',
    );
    expect(find.byType(SnackBar), findsOneWidget);

    await tapSave(t);
    await t.pumpAndSettle();
    expect(calls, 2);
    expect(popped, 'med1');
  });

  testWidgets('while saving the Save button is replaced by a spinner', (
    t,
  ) async {
    await open(
      t,
      initial: schedule,
      onCreate: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return 'm';
      },
    );
    await t.enterText(find.byType(TextField).first, 'Aspirin');
    await tapSave(t);
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('Save medicine'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.pumpAndSettle();
    expect(popped, 'm');
  });

  testWidgets('dose amount is parsed as a number', (t) async {
    Medication? saved;
    await open(
      t,
      initial: schedule,
      onCreate: (m) async {
        saved = m;
        return 'm';
      },
    );
    await t.enterText(find.byType(TextField).first, 'Aspirin');
    await t.enterText(find.byKey(const Key('med-form-amount')), '1.5');
    await tapSave(t);
    await t.pumpAndSettle();
    expect(saved!.doseAmount, 1.5);
  });

  group('In stock', () {
    Future<void> fillAndSave(WidgetTester t, {String? stock}) async {
      await t.enterText(find.byType(TextField).first, 'Metformin');
      if (stock != null) {
        await t.enterText(find.byKey(const Key('add-med-stock')), stock);
      }
      await tapSave(t);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
    }

    testWidgets('the screen asks how many the person has', (t) async {
      await open(t, initial: schedule);
      expect(find.text('In stock'), findsOneWidget);
      expect(find.text('How many do you have now?'), findsOneWidget);
      expect(find.byKey(const Key('add-med-stock')), findsOneWidget);
    });

    testWidgets('the count is saved for the NEW medicine, with the profile', (
      t,
    ) async {
      final calls = <List<Object>>[];
      await open(
        t,
        initial: schedule,
        onCreate: (_) async => 'med42',
        onSetStock: (profile, med, count) async =>
            calls.add([profile, med, count]),
      );
      await fillAndSave(t, stock: '30');
      expect(calls, [
        ['p1', 'med42', 30],
      ]);
      expect(popped, 'med42');
    });

    testWidgets('0 is a real answer: "I have none" is saved', (t) async {
      final counts = <int>[];
      await open(
        t,
        initial: schedule,
        onSetStock: (_, _, c) async => counts.add(c),
      );
      await fillAndSave(t, stock: '0');
      expect(counts, [0]);
    });

    testWidgets('left empty: no stock is written (it is simply unknown)', (
      t,
    ) async {
      var calls = 0;
      await open(t, initial: schedule, onSetStock: (_, _, _) async => calls++);
      await fillAndSave(t);
      expect(calls, 0);
      expect(popped, 'med1');
    });

    testWidgets('only digits can be typed', (t) async {
      await open(t, initial: schedule);
      await t.enterText(find.byKey(const Key('add-med-stock')), '1a2-3.4 5');
      await t.pump();
      expect(
        t
            .widget<TextField>(find.byKey(const Key('add-med-stock')))
            .controller!
            .text,
        '12345',
      );
    });

    testWidgets('a number over the limit is refused and nothing is created', (
      t,
    ) async {
      var created = 0;
      await open(
        t,
        initial: schedule,
        onCreate: (_) async {
          created++;
          return 'x';
        },
      );
      await fillAndSave(t, stock: '100001');
      expect(find.text('Enter a number up to 100000.'), findsOneWidget);
      expect(created, 0);
      expect(closed, isFalse);
    });

    testWidgets('100000 (the limit) is accepted', (t) async {
      final counts = <int>[];
      await open(
        t,
        initial: schedule,
        onSetStock: (_, _, c) async => counts.add(c),
      );
      await fillAndSave(t, stock: '100000');
      expect(counts, [100000]);
    });

    testWidgets(
      'if only the stock save fails the medicine is kept and the person is told',
      (t) async {
        await open(
          t,
          initial: schedule,
          onSetStock: (_, _, _) async => throw StateError('denied'),
        );
        await fillAndSave(t, stock: '30');
        await t.pump(const Duration(milliseconds: 400));
        expect(popped, 'med1', reason: 'the medicine was saved');
        expect(closed, isTrue);
        expect(
          find.textContaining('could not be saved. Set it in Inventory'),
          findsOneWidget,
        );
      },
    );

    testWidgets('no overflow on a small phone with big text', (t) async {
      t.view.physicalSize = const Size(640, 2400);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: AddMedicationManualScreen(
            profileId: 'p1',
            initialSchedule: schedule,
            onCreate: (_) async => 'm',
            onSetStock: (_, _, _) async {},
          ),
        ),
      );
      await t.pump();
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('a save that is only queued still closes the screen', (t) async {
    final never = Completer<String>();
    await open(t, initial: schedule, onCreate: (_) => never.future);
    await t.enterText(find.byType(TextField).first, 'Aspirin');
    await tapSave(t);
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(closed, isTrue);
    expect(popped, '', reason: 'saved, but the id is not back yet');
  });
}
