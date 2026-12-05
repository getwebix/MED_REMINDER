import 'package:flutter/foundation.dart';

import '../../core/doctors/prescriber_models.dart';
import '../../core/services/pro_access.dart';
import '../../models/medication.dart';
import '../../repositories/firebase_appointment_repository.dart';
import '../../repositories/firebase_prescriber_repository.dart';
import '../../repositories/medication_repository.dart';

/// What the Doctors list shows, read together.
///
/// Only the doctors themselves are essential. The medicines and the number of
/// appointments are extras: when they cannot be read they are null ("not
/// known"), never an empty list or a 0 that would be wrong.
class DoctorsSnapshot {
  const DoctorsSnapshot({
    required this.doctors,
    this.medicinesByDoctor,
    this.upcomingAppointments,
    this.canWrite = true,
  });

  /// A to Z.
  final List<Prescriber> doctors;

  /// The labels of the active medicines that name each doctor (by doctor id);
  /// null when the medicines could not be read.
  final Map<String, List<String>>? medicinesByDoctor;

  /// Appointments from now on; null when they could not be read.
  final int? upcomingAppointments;

  /// Whether this profile may add and change doctors (the plan allows it).
  final bool canWrite;
}

/// Where the Doctors list gets its data from. A seam, so the screen can be
/// tested without Firebase.
abstract class DoctorsSource {
  /// Throws when the doctors cannot be read.
  Future<DoctorsSnapshot> load(String profileId);
}

/// The real source: Firestore.
class FirebaseDoctorsSource implements DoctorsSource {
  @override
  Future<DoctorsSnapshot> load(String profileId) async {
    final doctors = await FirebasePrescriberRepository.instance.list(profileId);

    var canWrite = true;
    try {
      canWrite = await ProAccess.gate.canWrite(profileId);
    } catch (e) {
      // Unknown: the form checks again when something is saved.
      debugPrint('Doctors: plan not read — $e');
    }

    Map<String, List<String>>? byDoctor;
    try {
      final meds = await MedicationRepository.instance
          .watchActiveMedications(profileId)
          .first;
      byDoctor = <String, List<String>>{};
      for (final m in meds) {
        final id = m.prescriberId;
        if (id == null || id.isEmpty) continue;
        byDoctor.putIfAbsent(id, () => []).add(_label(m));
      }
    } catch (e) {
      debugPrint('Doctors: medicines not read — $e');
    }

    int? upcoming;
    try {
      upcoming = (await FirebaseAppointmentRepository.instance.list(
        profileId,
        from: DateTime.now(),
      )).length;
    } catch (e) {
      debugPrint('Doctors: appointments not read — $e');
    }

    return DoctorsSnapshot(
      doctors: doctors,
      medicinesByDoctor: byDoctor,
      upcomingAppointments: upcoming,
      canWrite: canWrite,
    );
  }

  static String _label(Medication m) {
    final strength = m.strength?.trim() ?? '';
    return strength.isEmpty ? m.name : '${m.name} $strength';
  }
}
