import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/appointment_models.dart';
import 'package:med_remind_app/core/doctors/doctor_note_models.dart';
import 'package:med_remind_app/core/queued_write.dart';
import 'package:med_remind_app/features/meds/doctor_notes_screen.dart';
import 'package:med_remind_app/features/meds/doctor_notes_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeNotes implements DoctorNotesSource {
  FakeNotes(this.snapshot);
  DoctorNotesSnapshot snapshot;
  Object? loadError;
  Object? writeError;
  SaveOutcome outcome = SaveOutcome.saved;
  int loads = 0;
  final calls = <String>[];

  @override
  Future<DoctorNotesSnapshot> load(String profileId) async {
    loads++;
    if (loadError != null) throw loadError!;
    return snapshot;
  }

  Future<SaveOutcome> _w(String call) async {
    if (writeError != null) throw writeError!;
    calls.add(call);
    return outcome;
  }

  @override
  Future<SaveOutcome> add(String p, String body, {String? appointmentId}) =>
      _w('add:$body:${appointmentId ?? ''}');

  @override
  Future<SaveOutcome> editBody(String p, String id, String body) =>
      _w('edit:$id:$body');

  @override
  Future<SaveOutcome> markDone(String p, String id) => _w('done:$id');

  @override
  Future<SaveOutcome> reopen(String p, String id) => _w('reopen:$id');

  @override
  Future<SaveOutcome> delete(String p, String id) => _w('delete:$id');

  @override
  Future<SaveOutcome> clearDone(String p) => _w('clear');
}

/// 15 Dec 2026, 10:00.
DateTime clock() => DateTime(2026, 12, 15, 10);

final open1 = DoctorNote(
  id: 'n1',
  body: 'Ask about the dose of metformin',
  createdAt: DateTime(2026, 12, 15, 8),
);
final open2 = DoctorNote(
  id: 'n2',
  body: 'Dizziness in the morning',
  createdAt: DateTime(2026, 12, 14, 20),
  appointmentId: 'a1',
);
final done1 = DoctorNote(
  id: 'n3',
  body: 'Flu shot',
  createdAt: DateTime(2026, 12, 1, 9),
  doneAt: DateTime(2026, 12, 10, 9),
);
final next = Appointment(id: 'a1', startsAt: DateTime(2026, 12, 20, 9));

DoctorNotesSnapshot snap({
  List<DoctorNote>? notes,
  Appointment? nextAppointment,
  bool canWrite = true,
}) => DoctorNotesSnapshot(
  notes: notes ?? [open1, open2, done1],
  nextAppointment: nextAppointment,
  upcoming: nextAppointment == null ? const [] : [nextAppointment],
  canWrite: canWrite,
);

Future<void> open(
  WidgetTester t,
  FakeNotes fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 2000),
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NotesForDoctorScreen(
        key: UniqueKey(),
        source: fake,
        profileId: 'p',
        clock: clock,
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  group('The list', () {
    testWidgets('shows the notes, the counts and the empty state', (t) async {
      await open(t, FakeNotes(snap()));
      expect(find.text('Ask about the dose of metformin'), findsOneWidget);
      expect(find.text('2 open · 1 discussed'), findsOneWidget);
      expect(find.text('Discussed'), findsOneWidget);
    });

    testWidgets('no notes: the empty state', (t) async {
      await open(t, FakeNotes(snap(notes: [])));
      expect(f('notes-empty'), findsOneWidget);
    });

    testWidgets('load failure shows a message and retries', (t) async {
      final fake = FakeNotes(snap())..loadError = StateError('boom');
      await open(t, fake);
      expect(f('notes-error'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      fake.loadError = null;
      await t.tap(f('notes-retry'));
      await t.pumpAndSettle();
      expect(find.text('Dizziness in the morning'), findsOneWidget);
    });

    testWidgets('a note linked to the next appointment shows the tag', (
      t,
    ) async {
      await open(t, FakeNotes(snap(nextAppointment: next)));
      expect(find.textContaining('Appointment: '), findsOneWidget);
      expect(f('notes-next'), findsOneWidget);
    });

    testWidgets('a failed refresh keeps the notes already on screen', (
      t,
    ) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      fake.loadError = StateError('x');
      await t.tap(f('note-check-n1'));
      await t.pumpAndSettle();
      expect(find.text('Ask about the dose of metformin'), findsOneWidget);
      expect(find.textContaining('Could not load notes'), findsOneWidget);
    });
  });

  group('Adding', () {
    testWidgets('an empty note shows an error under the field', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('notes-add'));
      await t.pump();
      expect(f('notes-input-error'), findsOneWidget);
      expect(fake.calls, isEmpty);
      await t.enterText(f('notes-input'), 'x');
      await t.pump();
      expect(f('notes-input-error'), findsNothing);
    });

    testWidgets('adds a trimmed note and clears the field', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.enterText(f('notes-input'), '  Ask about sleep  ');
      await t.tap(f('notes-add'));
      await t.pumpAndSettle();
      expect(fake.calls, ['add:Ask about sleep:']);
      expect(t.widget<TextField>(f('notes-input')).controller!.text, '');
    });

    testWidgets('the link switch ties the note to the next appointment', (
      t,
    ) async {
      final fake = FakeNotes(snap(nextAppointment: next));
      await open(t, fake);
      await t.tap(f('notes-link'));
      await t.pump();
      await t.enterText(f('notes-input'), 'Ask about sleep');
      await t.tap(f('notes-add'));
      await t.pumpAndSettle();
      expect(fake.calls, ['add:Ask about sleep:a1']);
      expect(t.widget<Switch>(f('notes-link-switch')).value, isFalse);
    });

    testWidgets('a failed add keeps the text and says so', (t) async {
      final fake = FakeNotes(snap())..writeError = StateError('boom');
      await open(t, fake);
      await t.enterText(f('notes-input'), 'Ask about sleep');
      await t.tap(f('notes-add'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not save the note'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(
        t.widget<TextField>(f('notes-input')).controller!.text,
        'Ask about sleep',
      );
    });

    testWidgets('saved offline says so', (t) async {
      final fake = FakeNotes(snap())..outcome = SaveOutcome.queued;
      await open(t, fake);
      await t.enterText(f('notes-input'), 'Ask about sleep');
      await t.tap(f('notes-add'));
      await t.pumpAndSettle();
      expect(find.textContaining('Saved on this phone'), findsOneWidget);
    });

    testWidgets('a read-only plan shows the plan dialog', (t) async {
      final fake = FakeNotes(snap(canWrite: false));
      await open(t, fake);
      await t.enterText(f('notes-input'), 'x');
      await t.tap(f('notes-add'));
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(fake.calls, isEmpty);
    });
  });

  group('Changing', () {
    testWidgets('ticking an open note marks it discussed; a done one reopens', (
      t,
    ) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-check-n1'));
      await t.pumpAndSettle();
      await t.tap(f('note-check-n3'));
      await t.pumpAndSettle();
      expect(fake.calls, ['done:n1', 'reopen:n3']);
    });

    testWidgets('the tick is a labelled checkbox of at least 44', (t) async {
      await open(t, FakeNotes(snap()));
      final h = t.ensureSemantics();
      final node = t.getSemantics(f('note-check-n3'));
      expect(node.label, 'Flu shot');
      expect(
        node.flagsCollection.isChecked.toString(),
        isNot(contains('none')),
      );
      expect(t.getSize(f('note-check-n3')).width, greaterThanOrEqualTo(44));
      expect(t.getSize(f('note-delete-n1')).height, greaterThanOrEqualTo(44));
      h.dispose();
    });

    testWidgets('editing saves the new text', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-text-n1'));
      await t.pumpAndSettle();
      await t.enterText(f('notes-edit-input'), 'New text');
      await t.tap(f('notes-edit-save'));
      await t.pumpAndSettle();
      expect(fake.calls, ['edit:n1:New text']);
    });

    testWidgets('editing to empty keeps the dialog open with an error', (
      t,
    ) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-text-n1'));
      await t.pumpAndSettle();
      await t.enterText(f('notes-edit-input'), '   ');
      await t.tap(f('notes-edit-save'));
      await t.pumpAndSettle();
      expect(find.text('Please enter a question or note.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(fake.calls, isEmpty);
    });

    testWidgets('cancelling an edit changes nothing', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-text-n1'));
      await t.pumpAndSettle();
      await t.tap(f('notes-edit-cancel'));
      await t.pumpAndSettle();
      expect(fake.calls, isEmpty);
    });

    testWidgets('delete asks first, then deletes', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-delete-n1'));
      await t.pumpAndSettle();
      await t.tap(f('notes-confirm-cancel'));
      await t.pumpAndSettle();
      expect(fake.calls, isEmpty);
      await t.tap(f('note-delete-n1'));
      await t.pumpAndSettle();
      await t.tap(f('notes-confirm-ok'));
      await t.pumpAndSettle();
      expect(fake.calls, ['delete:n1']);
      expect(find.text('Note deleted'), findsOneWidget);
    });

    testWidgets('a failed delete says "delete", not "save"', (t) async {
      final fake = FakeNotes(snap())..writeError = StateError('x');
      await open(t, fake);
      await t.tap(f('note-delete-n1'));
      await t.pumpAndSettle();
      await t.tap(f('notes-confirm-ok'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not delete'), findsOneWidget);
      expect(find.textContaining('Could not save'), findsNothing);
    });

    testWidgets('clear discussed asks first and is off without any', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('notes-clear'));
      await t.pumpAndSettle();
      await t.tap(f('notes-confirm-ok'));
      await t.pumpAndSettle();
      expect(fake.calls, ['clear']);

      final none = FakeNotes(snap(notes: [open1]));
      await open(t, none);
      expect(t.widget<TextButton>(f('notes-clear')).onPressed, isNull);
    });

    testWidgets('the list refreshes in place after a change', (t) async {
      final fake = FakeNotes(snap());
      await open(t, fake);
      await t.tap(f('note-check-n1'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await t.pumpAndSettle();
      expect(fake.loads, 2);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            FakeNotes(
              snap(
                nextAppointment: next,
                notes: [
                  DoctorNote(
                    id: 'n1',
                    body:
                        'A very long question that keeps going and going '
                        'to see how the card wraps on a small screen',
                    createdAt: DateTime(2026, 12, 15, 8),
                    appointmentId: 'a1',
                  ),
                  done1,
                ],
              ),
            ),
            locale: Locale(code),
            screen: Size(w, 2200),
          );
          expect(t.takeException(), isNull);
          await t.tap(f('notes-add'));
          await t.pump();
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        FakeNotes(snap(nextAppointment: next)),
        screen: const Size(320, 3600),
      );
      expect(t.takeException(), isNull);
    });
  });
}
