import 'package:timezone/timezone.dart' as tz;

import '../../core/medicine_type.dart';
import '../../models/dose.dart';
import '../../repositories/medication_repository.dart';
import '../../repositories/dose_repository.dart';
import '../home/home_dose_source.dart';

/// What the Calendar and the Adherence Detail screens need from the backend.
/// A seam, so they can be tested without Firebase.
abstract class CalendarSource {
  /// The time zone the profile's doses are generated in.
  Future<tz.Location> zoneOf(String profileId);

  /// Doses whose time is in [startUtc, endUtc), live.
  Stream<List<Dose>> watchDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  );

  /// The same, read once.
  Future<List<Dose>> getDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  );

  /// What kind of medicine each medication is (by medication id), for the
  /// pictures. Active and archived: a dose may belong to a discontinued one.
  Future<Map<String, MedicineType>> medicineTypes(String profileId);

  /// Saves why a dose was missed.
  Future<void> saveMissedReason({
    required String profileId,
    required String doseId,
    required MissedDoseReason reason,
    String? reasonText,
  });
}

/// The real source: Firestore through [DoseRepository].
class FirebaseCalendarSource implements CalendarSource {
  FirebaseCalendarSource({DoseRepository? repository, HomeDoseSource? zones})
    : _repository = repository,
      _zones = zones ?? HomeDoseSource.firestore();

  final DoseRepository? _repository;
  final HomeDoseSource _zones;

  DoseRepository get _repo => _repository ?? DoseRepository.instance;

  @override
  Future<tz.Location> zoneOf(String profileId) => _zones.zoneOf(profileId);

  @override
  Stream<List<Dose>> watchDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) => _repo.watchDosesBetween(profileId, startUtc, endUtc);

  @override
  Future<List<Dose>> getDoses(
    String profileId,
    DateTime startUtc,
    DateTime endUtc,
  ) => _repo.getDosesBetween(profileId, startUtc, endUtc);

  @override
  Future<Map<String, MedicineType>> medicineTypes(String profileId) async {
    final meds = await MedicationRepository.instance
        .watchAllMedications(profileId)
        .first;
    return {for (final m in meds) m.id: medicineTypeFromForm(m.form)};
  }

  @override
  Future<void> saveMissedReason({
    required String profileId,
    required String doseId,
    required MissedDoseReason reason,
    String? reasonText,
  }) => _repo.updateMissedReason(
    profileId: profileId,
    doseId: doseId,
    reasonCode: reason,
    reasonText: reasonText,
  );
}
