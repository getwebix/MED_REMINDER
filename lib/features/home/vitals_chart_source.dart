import '../../core/vitals/vital_types.dart';
import '../../repositories/firebase_vitals_repository.dart';
import 'vitals_chart_data.dart';

/// Loads the points of the Vitals Chart. The default reads Firestore; widget
/// tests pass a fake.
///
/// 7D / 30D / 90D read the raw readings (newest 500); 365D reads one point per
/// day (the day's average, from `vitalsDaily`) so a year never reads thousands
/// of documents.
typedef VitalsChartLoader = Future<List<VitalChartReading>> Function(
  String memberId,
  VitalKind kind,
  VitalChartRange range,
);

Future<List<VitalChartReading>> loadVitalsChartFromFirestore(
  String memberId,
  VitalKind kind,
  VitalChartRange range,
) async {
  final repo = FirebaseVitalsRepository.instance;
  final now = DateTime.now();
  final start = VitalsChartData.windowStart(range, now);

  if (range == VitalChartRange.days365) {
    return VitalsChartData.fromDaily(
      await repo.dailySummaries(memberId, kind, from: start, to: now),
    );
  }
  return VitalsChartData.fromReadings(
    await repo.list(memberId, kind, since: start, limit: 500),
  );
}
