import '../../core/reports/dose_report_mapper.dart';
import '../../core/reports/report_models.dart';
import '../../models/dose.dart';

/// One medicine's figures for the period.
class MedicationFigures {
  const MedicationFigures({
    required this.medicationId,
    required this.name,
    required this.doseLabel,
    required this.counts,
  });

  final String medicationId;
  final String name;

  /// What one dose is ("1 tablet"), from the first dose seen.
  final String doseLabel;

  final AdherenceCounts counts;
}

/// The numbers the Adherence Detail screen shows. They are worked out with
/// the SAME rules as the report ([DoseReportMapper] and [AdherenceCounts]), so
/// the screen and the report always agree: only doses with an outcome count
/// (taken, skipped, missed, or overdue which is missed), and the percentage is
/// taken / (taken + missed + skipped).
class AdherenceFigures {
  const AdherenceFigures({
    required this.total,
    required this.medications,
    required this.previousPercent,
  });

  /// The totals (of the chosen medicine, or of all).
  final AdherenceCounts total;

  /// Every medicine of the period (not filtered), best adherence first.
  final List<MedicationFigures> medications;

  /// The percentage of the period before, or null when it had no doses with
  /// an outcome (or could not be read): then there is nothing to compare.
  final int? previousPercent;

  /// How many points better (positive) or worse than the period before, or
  /// null when there is nothing to compare.
  int? get change {
    final before = previousPercent;
    if (before == null || total.decided == 0) return null;
    return total.percent - before;
  }

  static AdherenceFigures build({
    required Iterable<Dose> doses,
    Iterable<Dose>? previous,
    required DateTime now,
    String? medicationId,
  }) {
    final byMedication = <String, _Acc>{};
    var total = const AdherenceCounts();

    for (final dose in doses) {
      // PRN ("as needed") doses have no schedule to keep.
      if (dose.isPrn) continue;
      final status = DoseReportMapper.statusOf(dose, now);

      final acc = byMedication.putIfAbsent(
        dose.medicationId,
        () => _Acc(dose.medicationId, dose.medName, dose.doseLabel ?? ''),
      );
      acc.counts = acc.counts.plus(status);

      if (medicationId == null || medicationId == dose.medicationId) {
        total = total.plus(status);
      }
    }

    final medications = [
      for (final a in byMedication.values)
        MedicationFigures(
          medicationId: a.id,
          name: a.name,
          doseLabel: a.doseLabel,
          counts: a.counts,
        ),
    ]..sort(_bestFirst);

    int? previousPercent;
    if (previous != null) {
      var before = const AdherenceCounts();
      for (final dose in previous) {
        if (dose.isPrn) continue;
        if (medicationId != null && medicationId != dose.medicationId) continue;
        before = before.plus(DoseReportMapper.statusOf(dose, now));
      }
      if (before.decided > 0) previousPercent = before.percent;
    }

    return AdherenceFigures(
      total: total,
      medications: medications,
      previousPercent: previousPercent,
    );
  }

  /// Highest percent first, then more doses, then name.
  static int _bestFirst(MedicationFigures a, MedicationFigures b) {
    final p = b.counts.percent.compareTo(a.counts.percent);
    if (p != 0) return p;
    final n = b.counts.decided.compareTo(a.counts.decided);
    if (n != 0) return n;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}

class _Acc {
  _Acc(this.id, this.name, this.doseLabel);

  final String id;
  final String name;
  final String doseLabel;
  AdherenceCounts counts = const AdherenceCounts();
}
