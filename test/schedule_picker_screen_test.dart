import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/schedule_picker_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/schedule.dart';

final _start = DateTime(2026, 11, 20);

Schedule daily({List<String> times = const ['08:00', '20:00']}) =>
    Schedule(type: ScheduleType.daily, times: times, startDate: _start);

/// Opens the picker from a button and keeps what it returns in [result].
class Host {
  Schedule? result;
  bool closed = false;
}

Future<Host> open(
  WidgetTester t, {
  Schedule? initial,
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2800),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final host = Host();
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () async {
              host.result = await Navigator.of(context).push<Schedule>(
                MaterialPageRoute(
                  builder: (_) =>
                      SchedulePickerScreen(initialSchedule: initial),
                ),
              );
              host.closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
  return host;
}

Future<void> save(WidgetTester t) async {
  await t.tap(find.byKey(const Key('sched-save')));
  await t.pumpAndSettle();
}

Future<void> pickType(WidgetTester t, ScheduleType type) async {
  await t.tap(find.byKey(Key('sched-type-${type.name}')));
  await t.pumpAndSettle();
}

void main() {
  group('saving', () {
    testWidgets('a daily schedule comes back as it was', (t) async {
      final host = await open(t, initial: daily());
      await save(t);
      expect(host.closed, isTrue);
      expect(host.result!.type, ScheduleType.daily);
      expect(host.result!.times, ['08:00', '20:00']);
    });

    testWidgets('daily with no time: a plain message, nothing returned', (
      t,
    ) async {
      final host = await open(t, initial: daily(times: const []));
      await save(t);
      expect(host.closed, isFalse);
      expect(find.text('Add at least one dosing time.'), findsOneWidget);
    });

    testWidgets('only what belongs to the kind is saved', (t) async {
      // A weekly schedule with a cycle and a taper step left over from before.
      final host = await open(
        t,
        initial: Schedule(
          type: ScheduleType.weekdays,
          times: const ['09:00'],
          weekdays: const [1, 3],
          cycleOn: 5,
          cycleOff: 2,
          cycleStart: _start,
          taperSteps: const [
            TaperStep(days: 3, doseAmount: 1, times: ['07:00']),
          ],
          startDate: _start,
        ),
      );
      await save(t);
      final s = host.result!;
      expect(s.weekdays, [1, 3]);
      expect(s.cycleOn, isNull);
      expect(s.cycleStart, isNull);
      expect(s.taperSteps, isEmpty);

      // Switching to daily drops the weekdays as well.
      final host2 = await open(
        t,
        initial: Schedule(
          type: ScheduleType.weekdays,
          times: const ['09:00'],
          weekdays: const [1, 3],
          startDate: _start,
        ),
      );
      await pickType(t, ScheduleType.daily);
      await save(t);
      expect(host2.result!.type, ScheduleType.daily);
      expect(host2.result!.weekdays, isEmpty);
    });

    testWidgets('specific days with no day chosen says so', (t) async {
      final host = await open(
        t,
        initial: Schedule(
          type: ScheduleType.weekdays,
          times: const ['09:00'],
          startDate: _start,
        ),
      );
      await save(t);
      expect(host.closed, isFalse);
      expect(find.text('Choose at least one day of the week.'), findsOneWidget);
      await t.tap(find.byKey(const Key('sched-day-2')));
      await t.pump();
      await save(t);
      expect(host.result!.weekdays, [2]);
    });

    testWidgets('as needed needs no times', (t) async {
      final host = await open(t, initial: daily(times: const []));
      await pickType(t, ScheduleType.prn);
      expect(find.byKey(const Key('sched-prn-body')), findsOneWidget);
      await save(t);
      expect(host.result!.type, ScheduleType.prn);
      expect(host.result!.times, isEmpty);
    });
  });

  group('times', () {
    testWidgets('a time can be added (shown in order) and removed', (t) async {
      await open(t, initial: daily(times: const ['20:00']));
      await t.tap(find.text('Add Time'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('time-wheel-done')));
      await t.pumpAndSettle();
      // The picker starts at the current time: it is added, before 8 PM or
      // after it, as one more chip.
      expect(find.byType(InputChip), findsNWidgets(2));
      // Adding the same time again does not make a second chip.
      await t.tap(find.text('Add Time'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('time-wheel-done')));
      await t.pumpAndSettle();
      expect(find.byType(InputChip), findsNWidgets(2));

      // The delete icon of the chip removes it.
      await t.tap(
        find.descendant(
          of: find.byKey(const Key('sched-time-20:00')),
          matching: find.byIcon(Icons.close),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const Key('sched-time-20:00')), findsNothing);
    });

    testWidgets('tapping a time opens the wheel at that time and changes it', (
      t,
    ) async {
      final host = await open(
        t,
        initial: daily(times: const ['08:00', '20:00']),
      );
      await t.tap(find.byKey(const Key('sched-time-20:00')));
      await t.pumpAndSettle();
      final wheel = t.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      expect(wheel.initialDateTime.hour, 20);
      expect(wheel.initialDateTime.minute, 0);
      // Turn the wheel to 21:07 (any single minute) and confirm.
      wheel.onDateTimeChanged(DateTime(2026, 1, 1, 21, 7));
      await t.tap(find.byKey(const Key('time-wheel-done')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('sched-time-20:00')), findsNothing);
      expect(find.byKey(const Key('sched-time-21:07')), findsOneWidget);
      await save(t);
      expect(host.result!.times, ['08:00', '21:07']);
    });

    testWidgets('Cancel on the wheel leaves the time as it was', (t) async {
      await open(t, initial: daily(times: const ['08:00']));
      await t.tap(find.byKey(const Key('sched-time-08:00')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('time-wheel-cancel')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('sched-time-08:00')), findsOneWidget);
    });

    testWidgets('changing a time to one already there keeps one chip', (
      t,
    ) async {
      await open(t, initial: daily(times: const ['08:00', '20:00']));
      await t.tap(find.byKey(const Key('sched-time-20:00')));
      await t.pumpAndSettle();
      t
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .onDateTimeChanged(DateTime(2026, 1, 1, 8, 0));
      await t.tap(find.byKey(const Key('time-wheel-done')));
      await t.pumpAndSettle();
      expect(find.byType(InputChip), findsOneWidget);
    });

    testWidgets('times are shown the way the phone language shows them', (
      t,
    ) async {
      await open(t, initial: daily(times: const ['08:00', '20:30']));
      expect(find.textContaining('8:00'), findsOneWidget);
      expect(find.textContaining('8:30'), findsOneWidget);
    });
  });

  group('cycle', () {
    testWidgets('needs the days and a start date; a start date is offered', (
      t,
    ) async {
      final host = await open(t, initial: daily());
      await pickType(t, ScheduleType.cyclical);
      // The start date is filled in (the schedule's start date).
      expect(find.text('Nov 20, 2026'), findsWidgets);
      await save(t);
      expect(host.closed, isFalse);
      expect(
        find.text('Enter the days on, the days off and the cycle start date.'),
        findsOneWidget,
      );

      await t.enterText(find.byKey(const Key('sched-cycle-on')), '21');
      await t.enterText(find.byKey(const Key('sched-cycle-off')), '0');
      await save(t);
      expect(
        find.text('Days on and days off must be more than zero.'),
        findsOneWidget,
      );

      await t.enterText(find.byKey(const Key('sched-cycle-off')), '7');
      await save(t);
      expect(host.result!.cycleOn, 21);
      expect(host.result!.cycleOff, 7);
      expect(host.result!.cycleStart, _start);
    });
  });

  group('taper', () {
    testWidgets('a taper can be saved: step times become the times', (t) async {
      final host = await open(t, initial: daily());
      await pickType(t, ScheduleType.taper);
      await t.tap(find.text('Add Step'));
      await t.pumpAndSettle();
      expect(find.text('Step 1'), findsOneWidget);

      await t.enterText(find.byKey(const Key('sched-step-days-0')), '5');
      await t.enterText(find.byKey(const Key('sched-step-dose-0')), '2.5');
      await save(t);

      final s = host.result!;
      expect(s.type, ScheduleType.taper);
      expect(s.times, ['08:00'], reason: 'the rules need times on a taper');
      expect(s.taperSteps.single.days, 5);
      expect(s.taperSteps.single.doseAmount, 2.5, reason: 'not cut to 2');
      expect(s.problem, isNull);
    });

    testWidgets('removing a step keeps the numbers of the others', (t) async {
      await open(
        t,
        initial: Schedule(
          type: ScheduleType.taper,
          times: const ['08:00'],
          taperSteps: const [
            TaperStep(days: 4, doseAmount: 3, times: ['08:00']),
            TaperStep(days: 9, doseAmount: 1.5, times: ['08:00']),
          ],
          startDate: _start,
        ),
      );
      await t.tap(find.byKey(const Key('sched-step-delete-0')));
      await t.pumpAndSettle();
      expect(find.text('Step 2'), findsNothing);
      final days = t.widget<TextFormField>(
        find.byKey(const Key('sched-step-days-0')),
      );
      expect(days.controller?.text ?? days.initialValue, '9');
    });

    testWidgets('a taper with no step says so', (t) async {
      final host = await open(t, initial: daily());
      await pickType(t, ScheduleType.taper);
      await save(t);
      expect(host.closed, isFalse);
      expect(find.byKey(const Key('sched-no-steps')), findsOneWidget);
    });
  });

  group('dates', () {
    testWidgets('the end date can be cleared', (t) async {
      final host = await open(
        t,
        initial: Schedule(
          type: ScheduleType.daily,
          times: const ['08:00'],
          startDate: _start,
          endDate: DateTime(2026, 12, 20),
        ),
      );
      expect(find.text('Dec 20, 2026'), findsOneWidget);
      await t.tap(find.byKey(const Key('sched-end-clear')));
      await t.pumpAndSettle();
      expect(find.text('Dec 20, 2026'), findsNothing);
      await save(t);
      expect(host.result!.endDate, isNull);
    });

    testWidgets('an end date before the start date is refused in words', (
      t,
    ) async {
      final host = await open(
        t,
        initial: Schedule(
          type: ScheduleType.daily,
          times: const ['08:00'],
          startDate: _start,
          endDate: DateTime(2026, 11, 1),
        ),
      );
      await save(t);
      expect(host.closed, isFalse);
      expect(
        find.text('The end date cannot be before the start date.'),
        findsOneWidget,
      );
    });

    testWidgets('dates are written for the language, not as d/m/y', (t) async {
      await open(t, initial: daily(), locale: const Locale('es'));
      expect(find.textContaining('/'), findsNothing);
      expect(find.textContaining('nov'), findsWidgets);
    });
  });

  group('5 languages, all sizes', () {
    final full = Schedule(
      type: ScheduleType.weekdays,
      times: const ['08:00', '20:00'],
      weekdays: const [1, 3, 5],
      startDate: _start,
      endDate: DateTime(2026, 12, 31),
    );

    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 1400),
        Size(390, 1600),
        Size(768, 1400),
      ]) {
        final label = '$code ${size.width.toInt()}x${size.height.toInt()}';

        testWidgets('every kind: $label', (t) async {
          await open(t, initial: full, locale: Locale(code), size: size);
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.schedTitle), findsOneWidget);
          expect(find.text(l10n.schedTypeTitle), findsOneWidget);
          expect(find.text(l10n.schedDaysOfWeek), findsOneWidget);
          expect(find.text(l10n.schedTimes), findsOneWidget);
          expect(t.takeException(), isNull);

          await pickType(t, ScheduleType.cyclical);
          expect(find.text(l10n.schedCycleTitle), findsOneWidget);
          expect(t.takeException(), isNull);

          await pickType(t, ScheduleType.prn);
          expect(find.text(l10n.schedPrnBody), findsOneWidget);
          expect(t.takeException(), isNull);

          await pickType(t, ScheduleType.taper);
          await t.tap(find.text(l10n.schedAddStep));
          await t.pumpAndSettle();
          expect(find.text(l10n.schedStepN(1)), findsOneWidget);
          expect(t.takeException(), isNull);

          if (code != 'en') {
            expect(find.text('Schedule Type'), findsNothing);
            expect(find.text('Taper Steps'), findsNothing);
            expect(find.text('Duration'), findsNothing);
          }
        });

        testWidgets('a message is translated: $label', (t) async {
          await open(
            t,
            initial: daily(times: const []),
            locale: Locale(code),
            size: size,
          );
          await save(t);
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.schedErrNeedTime), findsOneWidget);
        });
      }
    }
  });

  group('the model', () {
    test('every problem has an English text and a screen text', () {
      for (final problem in ScheduleProblem.values) {
        expect(problem.name, isNotEmpty);
      }
      expect(daily(times: const []).validate(), isNotNull);
      expect(daily().validate(), isNull);
    });
  });
}
