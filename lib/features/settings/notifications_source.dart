import 'dart:async';

import '../../core/notification_privacy.dart';
import '../../core/services/reminder_scheduler.dart';
import '../../models/notification_settings.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/settings_repository.dart';

/// Where the Notifications screen reads and saves the preferences. The real
/// one uses Firestore and the reminder scheduler; tests use a fake.
abstract class NotificationsSource {
  /// The signed-in person (null or empty: nobody).
  String? get uid;

  /// The saved preferences (the defaults when none were saved). A failed read
  /// throws.
  Future<NotificationSettings> load(String uid);

  /// Saves the preferences (throws on failure).
  Future<void> save(String uid, NotificationSettings settings);

  /// Makes a saved choice take effect at once: the reminders that are already
  /// set are written again (with or without medicine names).
  void apply(NotificationSettings settings);
}

/// The real source.
class FirebaseNotificationsSource implements NotificationsSource {
  const FirebaseNotificationsSource();

  @override
  String? get uid => AuthRepository.instance.currentUid;

  @override
  Future<NotificationSettings> load(String uid) =>
      SettingsRepository.instance.loadSettings(uid);

  @override
  Future<void> save(String uid, NotificationSettings settings) =>
      SettingsRepository.instance.saveSettings(uid, settings);

  @override
  void apply(NotificationSettings settings) {
    NotificationPrivacy.instance.hideNames =
        settings.hideMedicineNamesOnLockScreen;
    unawaited(ReminderScheduler.instance.rescheduleAll());
  }
}
