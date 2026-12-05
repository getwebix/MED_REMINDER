import '../../core/doctors/appointment_models.dart';
import '../../core/doctors/prescriber_models.dart';
import '../../core/queued_write.dart';
import '../../core/services/appointment_reminders.dart';
import '../../core/services/pro_access.dart';
import '../../repositories/firebase_appointment_repository.dart';
import '../../repositories/firebase_prescriber_repository.dart';

/// Everything the Add / Edit Appointment form reads, writes and schedules. A
/// seam, so the form can be tested without Firebase or the phone's
/// notification system.
abstract class AppointmentFormSource {
  /// Whether this profile's plan allows saving. Throws when it is unknown.
  Future<bool> canWrite(String profileId);

  /// The profile's doctors. Throws when they cannot be read.
  Future<List<Prescriber>> doctors(String profileId);

  /// Saves a new appointment and returns it with its id.
  Future<({Appointment saved, SaveOutcome outcome})> add(
    String profileId,
    Appointment draft,
  );

  Future<SaveOutcome> update(String profileId, Appointment appointment);

  Future<SaveOutcome> delete(String profileId, String appointmentId);

  /// Sets the phone reminders of a saved appointment.
  Future<ReminderStatus> setReminders(
    String profileId,
    Appointment appointment, {
    String? doctorName,
  });

  Future<void> cancelReminders(Appointment appointment);
}

/// The real source: Firestore and the phone's notifications.
class FirebaseAppointmentFormSource implements AppointmentFormSource {
  FirebaseAppointmentRepository get _repo =>
      FirebaseAppointmentRepository.instance;

  @override
  Future<bool> canWrite(String profileId) => ProAccess.gate.canWrite(profileId);

  @override
  Future<List<Prescriber>> doctors(String profileId) =>
      FirebasePrescriberRepository.instance.list(profileId);

  @override
  Future<({Appointment saved, SaveOutcome outcome})> add(
    String profileId,
    Appointment draft,
  ) async {
    // The id is made on the phone, so a save that is still waiting for the
    // connection can be used (reminders) right away.
    final id = _repo.newId(profileId);
    final outcome = await queuedWrite(
      () => _repo.add(profileId, draft, id: id),
    );
    return (
      saved: Appointment(
        id: id,
        startsAt: draft.startsAt,
        prescriberId: draft.prescriberId,
        type: draft.type,
        location: draft.location,
        notes: draft.notes,
        reminderOffsets: Appointment.normalizeOffsets(draft.reminderOffsets),
      ),
      outcome: outcome,
    );
  }

  @override
  Future<SaveOutcome> update(String profileId, Appointment appointment) =>
      queuedWrite(() => _repo.update(profileId, appointment));

  @override
  Future<SaveOutcome> delete(String profileId, String appointmentId) =>
      queuedWrite(() => _repo.delete(profileId, appointmentId));

  @override
  Future<ReminderStatus> setReminders(
    String profileId,
    Appointment appointment, {
    String? doctorName,
  }) => AppointmentReminders.instance.schedule(
    profileId,
    appointment,
    doctorName: doctorName,
  );

  @override
  Future<void> cancelReminders(Appointment appointment) =>
      AppointmentReminders.instance.cancel(appointment);
}
