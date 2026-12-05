import 'package:flutter/foundation.dart';

import '../../core/doctors/appointment_models.dart';
import '../../core/doctors/doctor_note_models.dart';
import '../../core/queued_write.dart';
import '../../core/services/pro_access.dart';
import '../../repositories/firebase_appointment_repository.dart';
import '../../repositories/firebase_doctor_note_repository.dart';
import '../../repositories/firebase_prescriber_repository.dart';

/// What the Notes for Doctor screen shows, read together.
///
/// Only the notes are essential. The next appointment (for the card and the
/// "link" switch) is an extra: when it cannot be read it is simply left out.
class DoctorNotesSnapshot {
  const DoctorNotesSnapshot({
    required this.notes,
    this.nextAppointment,
    this.upcoming = const [],
    this.nextDoctorName,
    this.canWrite = true,
  });

  /// Open ones first (newest first), then the discussed ones.
  final List<DoctorNote> notes;

  final Appointment? nextAppointment;

  /// Upcoming appointments (to show which note is linked to which).
  final List<Appointment> upcoming;
  final String? nextDoctorName;

  /// Whether this profile may add and change notes (the plan allows it).
  final bool canWrite;
}

/// Everything the Notes for Doctor screen reads and writes. A seam, so the
/// screen can be tested without Firebase. Every write says whether the server
/// confirmed it or it is only kept on the phone for now.
abstract class DoctorNotesSource {
  /// Throws when the notes cannot be read.
  Future<DoctorNotesSnapshot> load(String profileId);

  Future<SaveOutcome> add(
    String profileId,
    String body, {
    String? appointmentId,
  });

  Future<SaveOutcome> editBody(String profileId, String noteId, String body);

  Future<SaveOutcome> markDone(String profileId, String noteId);

  Future<SaveOutcome> reopen(String profileId, String noteId);

  Future<SaveOutcome> delete(String profileId, String noteId);

  Future<SaveOutcome> clearDone(String profileId);
}

/// The real source: Firestore.
class FirebaseDoctorNotesSource implements DoctorNotesSource {
  FirebaseDoctorNoteRepository get _repo =>
      FirebaseDoctorNoteRepository.instance;

  @override
  Future<DoctorNotesSnapshot> load(String profileId) async {
    final notes = await _repo.list(profileId);

    var canWrite = true;
    try {
      canWrite = await ProAccess.gate.canWrite(profileId);
    } catch (e) {
      // Unknown: the server's rules decide when something is saved.
      debugPrint('DoctorNotes: plan not read — $e');
    }

    var upcoming = <Appointment>[];
    String? doctor;
    try {
      upcoming = await FirebaseAppointmentRepository.instance.list(
        profileId,
        from: DateTime.now(),
        limit: 50,
      );
      final doctorId = upcoming.isEmpty ? null : upcoming.first.prescriberId;
      if (doctorId != null) {
        doctor = (await FirebasePrescriberRepository.instance.get(
          profileId,
          doctorId,
        ))?.name;
      }
    } catch (e) {
      debugPrint('DoctorNotes: appointments not read — $e');
    }

    return DoctorNotesSnapshot(
      notes: notes,
      upcoming: upcoming,
      nextAppointment: upcoming.isEmpty ? null : upcoming.first,
      nextDoctorName: doctor,
      canWrite: canWrite,
    );
  }

  @override
  Future<SaveOutcome> add(
    String profileId,
    String body, {
    String? appointmentId,
  }) => queuedWrite(
    () => _repo.add(profileId, body, appointmentId: appointmentId),
  );

  @override
  Future<SaveOutcome> editBody(String profileId, String noteId, String body) =>
      queuedWrite(() => _repo.editBody(profileId, noteId, body));

  @override
  Future<SaveOutcome> markDone(String profileId, String noteId) =>
      queuedWrite(() => _repo.markDone(profileId, noteId));

  @override
  Future<SaveOutcome> reopen(String profileId, String noteId) =>
      queuedWrite(() => _repo.reopen(profileId, noteId));

  @override
  Future<SaveOutcome> delete(String profileId, String noteId) =>
      queuedWrite(() => _repo.delete(profileId, noteId));

  @override
  Future<SaveOutcome> clearDone(String profileId) =>
      queuedWrite(() => _repo.clearDone(profileId));
}
