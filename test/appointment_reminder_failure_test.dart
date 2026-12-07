import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/doctors/appointment_models.dart';
import 'package:med_remind_app/core/doctors/appointment_reminder_service.dart';
import 'package:med_remind_app/core/doctors/appointment_validator.dart';

class Backend implements AppointmentNotificationBackend {
  Backend(this.refuse);

  final bool Function(int call) refuse;
  int calls = 0;
  int set = 0;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
    DateTime? appointmentStart,
  }) async {
    if (refuse(++calls)) throw Exception('refused');
    set++;
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<List<PendingReminder>> pending() async => const [];
}

void main() {
  final now = DateTime(2026, 12, 7, 12);
  Appointment appointment(String id) => Appointment(
    id: id,
    startsAt: DateTime(2026, 12, 20, 10),
    type: AppointmentType.checkup,
    reminderOffsets: const [1440, 60],
  );

  Future<int> run(Backend b) => AppointmentReminderService(b).schedule(
    appointment('a1'),
    profileId: 'p1',
    title: 't',
    body: 'b',
    now: now,
  );

  test('one refused reminder does not stop the others', () async {
    final b = Backend((call) => call == 1);
    expect(await run(b), 1);
    expect(b.set, 1);
  });

  test('all refused is a failure', () async {
    await expectLater(run(Backend((_) => true)), throwsException);
  });

  test('sync goes on after an appointment that fails', () async {
    final b = Backend((call) => call <= 2);
    final result = await AppointmentReminderService(b).sync(
      profileId: 'p1',
      now: now,
      plans: [
        for (final id in ['a1', 'a2'])
          AppointmentReminderPlan(
            appointment: appointment(id),
            title: 't',
            body: 'b',
          ),
      ],
    );
    expect(result.scheduled, 2);
  });
}
