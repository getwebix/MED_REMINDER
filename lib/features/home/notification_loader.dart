import '../../core/inventory/inventory_repository.dart';
import '../../core/doctors/appointment_models.dart';
import '../../core/notification_feed.dart';
import '../../core/vitals/symptom_entry.dart';
import '../../models/dose.dart';
import 'notification_sources.dart';

/// The Notifications list of a profile, and how many of its sources failed.
class FeedLoad {
  const FeedLoad(this.items, this.failed);
  final List<FeedItem> items;
  final int failed;
}

/// Reads every source (each may fail on its own) and builds the list. Used by
/// the Notifications screen and by the red dot on the bells.
Future<FeedLoad> loadFeed(
  NotificationSources sources,
  String profileId,
  DateTime now,
) async {
  var failed = 0;

  // A closure, so a source that throws before it returns a Future (for
  // example Firebase not ready) is caught too.
  Future<T> guard<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      failed++;
      return fallback;
    }
  }

  final dosesF = guard<List<Dose>>(
    () => sources.todayDoses(profileId),
    const [],
  );
  final stockF = guard<List<InventoryItem>>(
    () => sources.inventory(profileId),
    const [],
  );
  final symptomsF = guard<List<SymptomEntry>>(
    () => sources.symptoms(
      profileId,
      now.subtract(NotificationFeed.symptomWindow),
    ),
    const [],
  );
  final apptsF = guard<List<Appointment>>(
    () => sources.appointments(profileId, now),
    const [],
  );
  final riskF = guard<bool>(() => sources.remindersAtRisk(), false);
  await Future.wait<Object>([dosesF, stockF, symptomsF, apptsF, riskF]);

  final doses = await dosesF;
  final stock = await stockF;
  final names = <String, String>{
    for (final i in stock) i.medicationId: i.medicineName,
  };

  final items = NotificationFeed.build(
    now: now,
    myUid: sources.myUid,
    todayDoses: doses,
    inventory: stock,
    symptoms: await symptomsF,
    appointments: await apptsF,
    remindersAtRisk: await riskF,
    medicineNames: names,
  );
  return FeedLoad(items, failed);
}
