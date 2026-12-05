import 'package:flutter/foundation.dart';

import '../../core/doctors/appointment_models.dart';
import '../../core/services/pro_access.dart';
import '../../repositories/firebase_appointment_repository.dart';
import '../../repositories/firebase_doctor_note_repository.dart';
import '../../repositories/firebase_prescriber_repository.dart';

/// What the Appointments list shows, read together.
///
/// Only the appointments are essential. The doctor names, the number of
/// doctors and of open questions are extras: when they cannot be read they are
/// null ("not known"), never an empty map or a 0 that would be wrong.
class AppointmentsSnapshot {
  const AppointmentsSnapshot({
    required this.appointments,
    this.doctorNames,
    this.doctorCount,
    this.openNotes,
    this.canWrite = true,
  });

  /// Upcoming and recent past ones, in any order.
  final List<Appointment> appointments;

  /// Doctor id to name; null when the doctors could not be read.
  final Map<String, String>? doctorNames;
  final int? doctorCount;
  final int? openNotes;

  /// Whether this profile may add appointments (the plan allows it).
  final bool canWrite;
}

/// Where the Appointments list gets its data from. A seam, so the screen can
/// be tested without Firebase.
abstract class AppointmentsSource {
  /// Throws when the appointments cannot be read.
  Future<AppointmentsSnapshot> load(String profileId, {DateTime? now});
}

/// The real source: Firestore.
class FirebaseAppointmentsSource implements AppointmentsSource {
  /// How many past appointments are read (the newest ones).
  static const int pastLimit = 100;

  @override
  Future<AppointmentsSnapshot> load(String profileId, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    final repo = FirebaseAppointmentRepository.instance;

    // Upcoming: the soonest 300. Past: the newest 100 (a long history must
    // never push the upcoming ones out of the list).
    final upcoming = await repo.list(profileId, from: t);
    final past = await repo.list(
      profileId,
      before: t,
      newestFirst: true,
      limit: pastLimit,
    );

    Map<String, String>? names;
    int? doctorCount;
    try {
      final doctors = await FirebasePrescriberRepository.instance.list(
        profileId,
      );
      names = {for (final d in doctors) d.id: d.name};
      doctorCount = doctors.length;
    } catch (e) {
      debugPrint('Appointments: doctors not read — $e');
    }

    var canWrite = true;
    try {
      canWrite = await ProAccess.gate.canWrite(profileId);
    } catch (e) {
      // Unknown: the form checks again when something is saved.
      debugPrint('Appointments: plan not read — $e');
    }

    int? openNotes;
    try {
      openNotes = await FirebaseDoctorNoteRepository.instance.openCount(
        profileId,
      );
    } catch (e) {
      debugPrint('Appointments: notes count not read — $e');
    }

    return AppointmentsSnapshot(
      appointments: [...upcoming, ...past],
      doctorNames: names,
      doctorCount: doctorCount,
      openNotes: openNotes,
      canWrite: canWrite,
    );
  }
}
