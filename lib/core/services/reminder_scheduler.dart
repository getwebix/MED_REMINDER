import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show DartPluginRegistrant, IsolateNameServer;

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../locale/locale_controller.dart';
import '../notification_privacy.dart';
import '../reminders/alarm_launch.dart';
import '../reminders/alarm_payload_store.dart';
import '../reminders/alarm_profiles.dart';
import '../reminders/alarm_style.dart';
import '../reminders/coalesced_run.dart';
import '../reminders/dose_alarm_controller.dart';
import '../reminders/dose_alarm_planner.dart';
import '../reminders/quiet_hours.dart';
import '../profile/profile_controller.dart';
import '../../models/dose.dart';
import '../../repositories/dose_repository.dart';
import '../../repositories/medication_repository.dart';
import '../doctors/appointment_reminder_service.dart';
import 'appointment_reminders.dart';
import 'reminder_action_queue.dart';
import '../../repositories/settings_repository.dart';

/// ============================================================
/// REMINDER SCHEDULER — M8, Spark-plan half
/// ============================================================
///
/// Schedules a local notification for every pending dose in the
/// next 48 hours. Runs entirely on the phone (no Cloud Functions),
/// so it works on the Firebase Spark plan.
///
/// Server push (caregiver / refill / appointment alerts) is a
/// separate concern and plugs in later via PushService; nothing in
/// this class changes when Blaze is enabled.
///
/// Refreshes on app start/resume, after any dose or medication change, and
/// when the selected profile changes. Overdue doses are marked missed first.
class ReminderScheduler with WidgetsBindingObserver {
  ReminderScheduler._();

  static final ReminderScheduler instance = ReminderScheduler._();

  /// Android fixes a channel's sound when the channel is first made, so the
  /// alarm sound needs a channel id of its own.
  static const String channelId = 'dose_alarms';
  static const String _oldChannelId = 'dose_reminders';

  /// The alarm notification when the app plays the sound itself
  /// (AlarmSoundService, Android): silent, so it is not heard twice.
  static const String silentChannelId = 'dose_alarms_app_sound';

  /// Read by the Android side at the dose time.
  static const String ownSoundKey = 'alarm_own_sound';

  /// What stays after an alarm has stopped by itself: no sound, same buttons.
  static const String quietChannelId = 'dose_reminders_quiet';

  /// "Notification only": an ordinary sound, once.
  static const String plainChannelId = 'dose_notifications';

  /// The made-up dose of the "Send a test" button. Answering it records nothing.
  static const String testDoseId = '__test__';

  /// Android's FLAG_INSISTENT: the sound repeats until the notification is
  /// answered, opened or removed.
  static const int _insistent = 4;

  /// The alarm tone chosen in the phone's own settings.
  static const AndroidNotificationSound _alarmSound =
      UriAndroidNotificationSound('content://settings/system/alarm_alert');
  static const String _icon = 'ic_stat_medication';

  /// Escalation repeats (PDF M8: default 10 min, from settings).
  static const int _escalationCount = DoseAlarmPlanner.escalationCount;

  /// Escalation interval in minutes — loaded from users/{uid}.settings,
  /// falls back to 10 if preferences haven't been saved yet.
  int _escalationMinutes = 10;
  bool _doseEnabled = true;

  static AppLocalizations get _l10n =>
      lookupAppLocalizations(LocaleController.instance.locale);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  late final CoalescedRun _reschedules = CoalescedRun(_runReschedule);
  String? _lastProfileId;

  // M21 step 4: "private" shows only a generic line on a locked screen (the
  // phone's own setting decides); "public" is used only when the user chose to
  // show the medicine name.
  @visibleForTesting
  static NotificationDetails detailsFor(
    bool hide,
    AppLocalizations l10n, {
    bool ownSound = false,
  }) => NotificationDetails(
    android: AndroidNotificationDetails(
      ownSound ? silentChannelId : channelId,
      ownSound ? l10n.notifChannelDoseAppSound : l10n.notifChannelDose,
      channelDescription: l10n.notifChannelDoseDesc,
      icon: _icon,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      // Asks Android to open the app over a locked or sleeping screen.
      // MainActivity covers every app screen while it does.
      fullScreenIntent: true,
      // With [ownSound] the app rings and vibrates on the alarm volume
      // itself, which phones in silent mode do not mute.
      playSound: !ownSound,
      sound: ownSound ? null : _alarmSound,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: !ownSound,
      additionalFlags: ownSound ? null : Int32List.fromList(const [_insistent]),
      timeoutAfter: DoseAlarmPlanner.ringFor.inMilliseconds,
      actions: _actions(l10n),
      visibility: _visibility(hide),
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// "Notification only": shown and heard once, never full screen.
  @visibleForTesting
  static NotificationDetails plainDetailsFor(
    bool hide,
    AppLocalizations l10n,
  ) => NotificationDetails(
    android: AndroidNotificationDetails(
      plainChannelId,
      l10n.notifChannelDosePlain,
      channelDescription: l10n.notifChannelDoseDesc,
      icon: _icon,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      actions: _actions(l10n),
      visibility: _visibility(hide),
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// [stays] is how long it is shown; null keeps it until the person acts.
  @visibleForTesting
  static NotificationDetails quietDetailsFor(
    bool hide,
    AppLocalizations l10n, {
    Duration? stays,
  }) => NotificationDetails(
    android: AndroidNotificationDetails(
      quietChannelId,
      l10n.notifChannelDoseQuiet,
      channelDescription: l10n.notifChannelDoseDesc,
      icon: _icon,
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
      category: AndroidNotificationCategory.reminder,
      timeoutAfter: stays?.inMilliseconds,
      actions: _actions(l10n),
      visibility: _visibility(hide),
    ),
  );

  static List<AndroidNotificationAction> _actions(AppLocalizations l10n) => [
    AndroidNotificationAction('taken', l10n.notifActionTaken),
    AndroidNotificationAction('skipped', l10n.notifActionSkip),
    AndroidNotificationAction('snooze', l10n.notifActionSnooze),
  ];

  static NotificationVisibility _visibility(bool hide) =>
      hide ? NotificationVisibility.private : NotificationVisibility.public;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  // ────────────────────────────────────────────────────────────
  // INIT
  // ────────────────────────────────────────────────────────────

  /// Call once at startup, after Firebase and ProfileController.
  Future<void> init() async {
    if (_initialized) return;

    await _setupTimeZone();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        iOS: DarwinInitializationSettings(
          // Asked explicitly from the onboarding screen (M8 step 5).
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _createChannel();
    listenForActions(() => unawaited(_applyQueuedActions()));
    DoseAlarmController.instance
      ..record = _recordAlarmAnswer
      ..silence = _silenceRinging;
    DoseAlarmController.instance.addListener(_watchForMoreAlarms);
    // The launching alarm can already be on screen (the plugin delivers it
    // while initializing), and then nothing notifies the listener again.
    _watchForMoreAlarms();
    await _showAlarmIfLaunched();
    // Buttons and texts of waiting reminders follow the app's language.
    LocaleController.instance.addListener(_onLanguageChanged);

    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    _lastProfileId = ProfileController.instance.memberId;
    ProfileController.instance.addListener(_onProfileChanged);
    debugPrint('ReminderScheduler: ready (tz: ${tz.local.name})');
  }

  static const String _actionPortName = 'medremind_reminder_actions';
  ReceivePort? _actionPort;

  /// A button pressed while the app is open is handled in another isolate, and
  /// no resume follows. That isolate calls [announceAction] so the queued
  /// action is applied now.
  @visibleForTesting
  void listenForActions(void Function() onAction) {
    _actionPort?.close();
    final port = _actionPort = ReceivePort();
    IsolateNameServer.removePortNameMapping(_actionPortName);
    IsolateNameServer.registerPortWithName(port.sendPort, _actionPortName);
    port.listen((_) => onAction());
  }

  /// Does nothing when the app is not running; the queue is replayed on open.
  @visibleForTesting
  static void announceAction() =>
      IsolateNameServer.lookupPortByName(_actionPortName)?.send(null);

  Future<void> _createChannel() async {
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        channelId,
        _l10n.notifChannelDose,
        description: _l10n.notifChannelDoseDesc,
        importance: Importance.max,
        playSound: true,
        sound: _alarmSound,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
      ),
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        silentChannelId,
        _l10n.notifChannelDoseAppSound,
        description: _l10n.notifChannelDoseDesc,
        importance: Importance.max,
        playSound: false,
        enableVibration: false,
      ),
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        quietChannelId,
        _l10n.notifChannelDoseQuiet,
        description: _l10n.notifChannelDoseDesc,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
      ),
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        plainChannelId,
        _l10n.notifChannelDosePlain,
        description: _l10n.notifChannelDoseDesc,
        importance: Importance.max,
      ),
    );
    await _android?.deleteNotificationChannel(channelId: _oldChannelId);
  }

  void _onLanguageChanged() {
    unawaited(_createChannel().then((_) => rescheduleAll()));
  }

  /// Removes every waiting notification. Used when the person signs out or
  /// deletes the account: their medicines must not appear on this phone after.
  Future<void> cancelEverything() async {
    try {
      await _plugin.cancelAll();
      await AlarmPayloadStore.keepOnly(const {});
    } catch (e) {
      debugPrint('ReminderScheduler: cancel all failed (${e.runtimeType})');
    }
  }

  /// Reminders must follow the selected member (caregiver switching profiles).
  void _onProfileChanged() {
    final profileId = ProfileController.instance.memberId;
    if (profileId == _lastProfileId) return;
    _lastProfileId = profileId;
    unawaited(rescheduleAll());
  }

  /// Back does not dismiss a medicine alarm. This observer is added before the
  /// app's own, so it is asked first.
  @override
  Future<bool> didPopRoute() async => DoseAlarmController.instance.active;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Actions tapped while the app was away take effect now.
    unawaited(_applyQueuedActions());
  }

  Future<void> _applyQueuedActions() async {
    await ReminderActionQueue.instance.replay();
    await rescheduleAll();
  }

  Future<void> _setupTimeZone() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      // Keeps UTC; reminders still fire, just at the wrong wall-clock time.
      debugPrint(
        'ReminderScheduler: timezone fallback to ${tz.local.name} ($e)',
      );
    }
  }

  // ────────────────────────────────────────────────────────────
  // PERMISSIONS (UI calls this from onboarding — M8 step 5)
  // ────────────────────────────────────────────────────────────

  /// Shows the system permission prompt(s). Returns false only when
  /// notifications were explicitly denied. Works on Android 13-16 and iOS.
  Future<bool> requestPermissions() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    final android = _android;
    if (android == null) return true;

    final allowed = await android.requestNotificationsPermission() ?? true;
    if (allowed) {
      await android.requestExactAlarmsPermission();
    }
    return allowed;
  }

  /// Are notifications allowed right now (system switch + runtime permission)?
  Future<bool> notificationsAllowed() async {
    if (!_initialized) await init();
    final android = _android;
    if (android != null) return await android.areNotificationsEnabled() ?? true;
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final p = await ios.checkPermissions();
      return p?.isEnabled ?? false;
    }
    return true;
  }

  /// Can exact alarms be set (Android 12+ "Alarms & reminders")? True on
  /// platforms that have no such switch.
  Future<bool> exactAlarmsAllowed() async {
    final android = _android;
    if (android == null) return true;
    try {
      return await android.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Opens the system "Alarms & reminders" page for this app.
  Future<void> requestExactAlarms() async {
    await _android?.requestExactAlarmsPermission();
  }

  /// Asks for the notification permission only (no second page opens).
  Future<bool> requestNotificationsOnly() async {
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    return requestPermissions();
  }

  // ────────────────────────────────────────────────────────────
  // SCHEDULING
  // ────────────────────────────────────────────────────────────

  /// Cancels every pending reminder and schedules the next 48 h again.
  /// Calls made during a run cause one more run afterwards.
  Future<void> rescheduleAll() => _reschedules();

  Future<void> _runReschedule() async {
    try {
      await _reschedule();
    } catch (e) {
      debugPrint('ReminderScheduler: reschedule failed: $e');
    }
  }

  /// Offline a Firestore write (and sometimes a read) gets no answer. Every
  /// step has a limit, so the alarms are still set from what the phone has.
  static const Duration _stepLimit = Duration(seconds: 8);

  Future<void> _reschedule() async {
    if (!_initialized) await init();

    final profileId = ProfileController.instance.memberId;
    if (profileId == null || profileId.isEmpty) {
      debugPrint('ReminderScheduler: no profile selected — skipping');
      return;
    }
    final people = await _alarmPeople(profileId);

    // Load the user's settings (they live under users/{uid}, not under the
    // profile): escalation interval and whether names are hidden on the lock
    // screen. A failure keeps the safe defaults (names hidden).
    try {
      final uid = AuthRepository.instance.currentUid;
      if (uid != null && uid.isNotEmpty) {
        final settings = await SettingsRepository.instance
            .getSettings(uid)
            .timeout(_stepLimit);
        _escalationMinutes = settings.escalationMinutes;
        _doseEnabled = settings.doseEnabled;
        PluginAppointmentBackend.quietHours = QuietHours.fromParts(
          enabled: settings.quietHoursEnabled,
          startHour: settings.quietStartHour,
          startMinute: settings.quietStartMinute,
          endHour: settings.quietEndHour,
          endMinute: settings.quietEndMinute,
        );
        NotificationPrivacy.instance.hideNames =
            settings.hideMedicineNamesOnLockScreen;
      }
    } catch (e) {
      debugPrint('ReminderScheduler: failed to load settings: $e');
    }

    final now = DateTime.now();
    // Everyone at once, so that one slow profile does not hold up the rest.
    final read = await Future.wait([
      for (final id in people.keys) _dosesOf(id, now),
    ]);
    final doses = [for (final list in read) ...?list];
    // Alarms of a profile that could not be read stay as they are.
    final unread = {
      for (var i = 0; i < read.length; i++)
        if (read[i] == null) people.keys.elementAt(i),
    };

    final plan = DoseAlarmPlanner.plan(
      doses: withQueuedAnswers(doses, await _queuedAnswers()),
      now: now,
      escalationMinutes: _escalationMinutes,
      doseEnabled: _doseEnabled,
      // On Android every alarm has a quiet follow-up, so half the room each.
      maxAlarms: Platform.isIOS
          ? DoseAlarmPlanner.iosAlarmCap
          : DoseAlarmPlanner.androidAlarmCap ~/ 2,
    );

    // Simple + idempotent; also clears dose notifications left from a previous
    // run. Appointment reminders (M16) are kept: they have their own sync.
    // The quiet follow-up of an alarm that is ringing right now is kept.
    final open = {
      for (final d in doses)
        if (d.status == DoseStatus.pending) d.id,
    };
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (!AppointmentReminderService.isAppointmentPayload(pending.payload) &&
          _parsePayload(pending.payload)?.doseId != testDoseId &&
          !unread.contains(_parsePayload(pending.payload)?.profileId) &&
          !keepsQuiet(pending.payload, now, open)) {
        await _plugin.cancel(id: pending.id);
      }
    }
    // A dose answered inside the app stops ringing too.
    for (final doseId in DoseAlarmPlanner.toSilence(doses, now)) {
      await cancelForDose(doseId);
    }

    // Remember only what is still waiting or on screen.
    try {
      await AlarmPayloadStore.keepOnly({
        for (final p in await _plugin.pendingNotificationRequests()) p.id,
        for (final n in await _plugin.getActiveNotifications()) ?n.id,
      });
    } catch (e) {
      debugPrint('ReminderScheduler: payload cleanup (${e.runtimeType})');
    }

    final mode = await _scheduleMode();
    final asAlarm = await AlarmStyle.isAlarm();
    final ownSound = await _useOwnSound(mode, asAlarm);
    // The Android side keeps only the earliest alarms of its own; a later
    // reminder keeps its notification sound, so it is never silent.
    final lastOwn = ownSound ? ownSoundUntil(plan, maxOwnSound) : null;
    final launches = <LaunchEntry>[];
    for (var i = 0; i < plan.length; i++) {
      final alarm = plan[i];
      // The next repeat of the same dose, if there is one.
      final next = i + 1 < plan.length && plan[i + 1].dose.id == alarm.dose.id
          ? plan[i + 1].at
          : null;
      await _scheduleOne(
        alarm,
        next: next,
        mode: mode,
        asAlarm: asAlarm,
        ownSound: lastOwn != null && !alarm.at.isAfter(lastOwn),
        person: people[alarm.dose.profileId],
        launches: launches,
      );
    }
    await AlarmLaunch.instance.replace(launches, keepProfiles: unread);

    debugPrint(
      'ReminderScheduler: ${plan.length} alarm(s) for '
      '${people.length} profile(s) '
      '(${mode.name}, dose reminders ${_doseEnabled ? "on" : "off"})',
    );

    // Appointment reminders follow the same triggers (start, resume, profile).
    await AppointmentReminders.instance
        .syncProfile(profileId)
        .timeout(_stepLimit);
  }

  /// An alarm gets a quiet follow-up for when it has stopped; a plain
  /// notification stays by itself.
  /// Whose doses ring here, with the name to show (null when there is only one
  /// person's own, where a name would say nothing).
  Future<Map<String, String?>> _alarmPeople(String selected) async {
    try {
      final uid = AuthRepository.instance.currentUid;
      if (uid == null || uid.isEmpty) return {selected: null};
      final ringing = AlarmProfiles.ringing(
        await AlarmProfiles.load(uid).timeout(_stepLimit),
        await AlarmProfiles.sharedOn(uid),
      );
      if (ringing.isEmpty) return {};
      final named = ringing.length > 1 || !ringing.first.own;
      return {
        for (final p in ringing)
          p.id: named && p.name.isNotEmpty ? p.name : null,
      };
    } catch (e) {
      debugPrint('ReminderScheduler: profiles not read (${e.runtimeType})');
      return {selected: null};
    }
  }

  /// The doses of one profile for the coming days; null when not readable.
  Future<List<Dose>?> _dosesOf(String profileId, DateTime now) async {
    // Close out overdue doses first (Spark has no scheduled functions).
    try {
      await DoseRepository.instance
          .markOverdueDosesMissed(profileId)
          .timeout(_stepLimit);
    } catch (e) {
      debugPrint('ReminderScheduler: overdue sweep (${e.runtimeType})');
    }
    // Keep the 14-day dose window filled (finding 1); cheap, throttled.
    try {
      await MedicationRepository.instance
          .topUpDoses(profileId)
          .timeout(_stepLimit);
    } catch (e) {
      debugPrint('ReminderScheduler: top-up not finished (${e.runtimeType})');
    }
    try {
      return await DoseRepository.instance
          .getDosesForDateRange(
            profileId,
            now,
            now.add(DoseAlarmPlanner.window),
          )
          .timeout(_stepLimit);
    } catch (e) {
      debugPrint('ReminderScheduler: doses not read (${e.runtimeType})');
      return null;
    }
  }

  Future<void> _scheduleOne(
    PlannedAlarm alarm, {
    String? person,
    required DateTime? next,
    required AndroidScheduleMode mode,
    required bool asAlarm,
    bool ownSound = false,
    List<LaunchEntry>? launches,
  }) async {
    final dose = alarm.dose;
    // The last four are what the alarm screen shows.
    final target = {
      'doseId': dose.id,
      'profileId': dose.profileId,
      'medName': dose.medName,
      'doseLabel': dose.doseLabel,
      'at': dose.scheduledAt.toUtc().toIso8601String(),
      'hide': NotificationPrivacy.instance.hideNames,
      'person': ?person,
    };
    final id = _idFor(alarm.key);
    final payload = jsonEncode(target);
    final set = await _schedule(
      id: id,
      at: alarm.at,
      dose: dose,
      payload: payload,
      mode: mode,
      person: person,
      details: asAlarm
          ? (ownSound
                ? detailsFor(
                    NotificationPrivacy.instance.hideNames,
                    _l10n,
                    ownSound: true,
                  )
                : null)
          : plainDetailsFor(NotificationPrivacy.instance.hideNames, _l10n),
    );
    if (set == 1 && asAlarm && _android != null) {
      launches?.add(LaunchEntry(id: id, at: alarm.at, payload: payload));
    }
    if (_android == null || !asAlarm || next == null && dose.id == testDoseId) {
      return;
    }
    final quietAt = alarm.at.add(DoseAlarmPlanner.ringFor);
    await _schedule(
      id: _idFor(_quietKey(alarm.key)),
      at: quietAt,
      dose: dose,
      payload: jsonEncode({
        ...target,
        'quietAfter': alarm.at.toUtc().toIso8601String(),
      }),
      mode: mode,
      person: person,
      // Gone when the next repeat rings, so they do not pile up.
      details: quietDetailsFor(
        NotificationPrivacy.instance.hideNames,
        _l10n,
        stays: next?.difference(quietAt),
      ),
    );
  }

  static String _quietKey(String alarmKey) => '$alarmKey~quiet';

  /// True for a waiting follow-up whose alarm has already gone off and whose
  /// dose is still unanswered.
  @visibleForTesting
  static bool keepsQuiet(String? payload, DateTime now, Set<String> openDoses) {
    if (payload == null) return false;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      final rang = DateTime.tryParse(map['quietAfter'] as String? ?? '');
      return rang != null &&
          !rang.isAfter(now) &&
          openDoses.contains(map['doseId']);
    } catch (_) {
      return false;
    }
  }

  Future<int> _schedule({
    required int id,
    required DateTime at,
    required Dose dose,
    required String payload,
    required AndroidScheduleMode mode,
    NotificationDetails? details,
    String? person,
  }) async {
    // The plan was made a moment ago; by now an alarm that was seconds away
    // can be in the past, and the plugin throws for a past date. One such
    // alarm must not abort the whole reschedule (real phone log: "Must be a
    // date in the future" cancelled everything after it).
    if (!at.isAfter(DateTime.now().add(const Duration(seconds: 2)))) {
      return 0;
    }
    final hide = NotificationPrivacy.instance.hideNames;
    final l10n = _l10n;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: ReminderText.forPerson(
          person,
          ReminderText.title(l10n, hide: hide, medName: dose.medName),
        ),
        body: ReminderText.body(l10n, hide: hide, doseLabel: dose.doseLabel),
        scheduledDate: tz.TZDateTime.from(at.toLocal(), tz.local),
        notificationDetails: details ?? detailsFor(hide, l10n),
        androidScheduleMode: mode,
        payload: payload,
      );
      await AlarmPayloadStore.save(id, payload);
      return 1;
    } catch (e) {
      debugPrint('ReminderScheduler: one alarm failed (${e.runtimeType})');
      return 0;
    }
  }

  /// The app plays the alarm sound itself only where its own exact alarm may
  /// start that sound from the background: Android, alarm style, exact alarms
  /// allowed. Otherwise the notification keeps its own sound. The choice and
  /// the words of the "ringing" line are stored for the Android side.
  Future<bool> _useOwnSound(AndroidScheduleMode mode, bool asAlarm) async {
    final own =
        _android != null &&
        asAlarm &&
        mode == AndroidScheduleMode.exactAllowWhileIdle;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(ownSoundKey, own);
      await prefs.setString('alarm_sound_text', _l10n.alarmSoundRinging);
      await prefs.setString(
        'alarm_sound_channel',
        _l10n.notifChannelAlarmSound,
      );
      await prefs.setString('alarm_sound_stop', _l10n.alarmSoundStop);
    } catch (e) {
      debugPrint(
        'ReminderScheduler: sound choice not saved (${e.runtimeType})',
      );
      return false;
    }
    return own;
  }

  /// Alarms the app rings itself, at most (AlarmLaunch.kt keeps 100; the
  /// rest is room for a snooze and the test).
  static const int maxOwnSound = 90;

  /// The time of the [max]-th earliest alarm of [plan]: alarms up to it are
  /// rung by the app, later ones by their notification. Null for none.
  @visibleForTesting
  static DateTime? ownSoundUntil(List<PlannedAlarm> plan, int max) {
    if (plan.isEmpty || max <= 0) return null;
    final times = [for (final a in plan) a.at]..sort();
    return times[(max < times.length ? max : times.length) - 1];
  }

  Future<Map<String, ({String action, DateTime? snoozeUntil})>>
  _queuedAnswers() async {
    try {
      return await ReminderActionQueue.instance.pending();
    } catch (_) {
      return const {};
    }
  }

  /// Doses as they will be once the queued button presses reach the
  /// database: answered ones are left out, snoozed ones ring at the snooze.
  @visibleForTesting
  static List<Dose> withQueuedAnswers(
    Iterable<Dose> doses,
    Map<String, ({String action, DateTime? snoozeUntil})> queued,
  ) => [
    for (final dose in doses)
      if (queued[dose.id] case final q?)
        if (q.action == 'snooze' && q.snoozeUntil != null)
          dose.copyWith(
            snoozedUntil: q.snoozeUntil,
            missDeadline: dose.missDeadline.isAfter(q.snoozeUntil!)
                ? dose.missDeadline
                : q.snoozeUntil!.add(const Duration(minutes: 30)),
          )
        else
          ...[]
      else
        dose,
  ];

  /// Snooze pressed on a notification, maybe with the app closed: the next
  /// alarm is set here at once, without the database (that can take long
  /// on a slow line, or wait until the app is opened).
  Future<void> scheduleSnoozeNow(String? payload, int minutes) async {
    if (_android == null || payload == null) return;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      if (tz.local.name == 'UTC') await _setupTimeZone();
      // This isolate has no settings loaded: the reminder keeps its own.
      NotificationPrivacy.instance.hideNames = map['hide'] == true;
      final now = DateTime.now();
      final at = now.add(Duration(minutes: minutes));
      final dose = Dose(
        id: map['doseId'] as String,
        profileId: map['profileId'] as String,
        medicationId: '',
        medName: map['medName'] as String? ?? '',
        doseLabel: map['doseLabel'] as String? ?? '',
        scheduledAt: DateTime.tryParse(map['at'] as String? ?? '') ?? now,
        missDeadline: at.add(const Duration(minutes: 30)),
        snoozedUntil: at,
        createdAt: now,
      );
      final mode = await _scheduleMode();
      final asAlarm = await AlarmStyle.isAlarm();
      final launches = <LaunchEntry>[];
      await _scheduleOne(
        PlannedAlarm(dose: dose, index: 0, at: at),
        person: map['person'] as String?,
        next: null,
        mode: mode,
        asAlarm: asAlarm,
        ownSound: await _useOwnSound(mode, asAlarm),
        launches: launches,
      );
      for (final entry in launches) {
        await AlarmLaunch.instance.add(entry);
      }
    } catch (e) {
      debugPrint('ReminderScheduler: snooze not set (${e.runtimeType})');
    }
  }

  /// Exact alarms need a user grant on Android 14+; fall back to inexact.
  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _android;
    if (android == null) return AndroidScheduleMode.inexactAllowWhileIdle;
    try {
      final exact = await android.canScheduleExactNotifications() ?? false;
      return exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  /// Cancels every alert for one dose (the reminder + its escalations).
  Future<void> cancelForDose(String doseId) async {
    for (var i = 0; i <= _escalationCount; i++) {
      final key = i == 0 ? doseId : '$doseId#$i';
      await _plugin.cancel(id: _idFor(key));
      await _plugin.cancel(id: _idFor(_quietKey(key)));
    }
    await AlarmLaunch.instance.cancelDose(doseId);
  }

  /// Stable across app restarts (unlike String.hashCode).
  static int _idFor(String doseId) {
    var hash = 7;
    for (final unit in doseId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash == 0 ? 1 : hash;
  }

  // ────────────────────────────────────────────────────────────
  // HANDLERS
  // ────────────────────────────────────────────────────────────

  void _onNotificationResponse(NotificationResponse response) {
    final action = response.actionId;
    if (action != null) {
      // Actions normally land in the background isolate; this covers the
      // case where the app is already in the foreground.
      unawaited(_handleAction(action, response.payload));
      return;
    }
    // Tapped, or opened by the system as a full-screen alarm.
    unawaited(_showAlarm(response.payload));
  }

  /// The app was started by an alarm or by tapping a reminder.
  Future<void> _showAlarmIfLaunched() async {
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (!(launch?.didNotificationLaunchApp ?? false)) return;
      if (response == null || response.actionId != null) return;
      await _showAlarm(response.payload);
    } catch (e) {
      debugPrint('ReminderScheduler: no launch details (${e.runtimeType})');
    }
  }

  /// Shows this dose and every other one whose reminder is on screen now.
  Future<void> _showAlarm(String? payload) async {
    if (_android == null) return;
    final first = AlarmRequest.parse(payload);
    if (first == null) return;
    DoseAlarmController.instance.show([first, ...await _onScreen()]);
    await _ringOwnSound();
  }

  /// The doses whose reminder is on screen now; [ringingOnly] leaves out the
  /// quiet follow-ups.
  Future<List<AlarmRequest>> _onScreen({bool ringingOnly = false}) async {
    try {
      final ids = [
        for (final shown in await _plugin.getActiveNotifications())
          if (shown.id != null &&
              (shown.channelId == channelId ||
                  shown.channelId == silentChannelId ||
                  (!ringingOnly &&
                      (shown.channelId == quietChannelId ||
                          shown.channelId == plainChannelId))))
            shown.id!,
      ];
      return [
        for (final payload in await AlarmPayloadStore.read(ids))
          ?AlarmRequest.parse(payload),
      ];
    } catch (e) {
      debugPrint('ReminderScheduler: active list failed (${e.runtimeType})');
      return const [];
    }
  }

  /// Starts the app's own sound for every alarm notification on screen
  /// (silent channel); the Android side does nothing when the app does not
  /// play the sound itself, or after "Stop sound".
  Future<void> _ringOwnSound() async {
    try {
      final ids = [
        for (final shown in await _plugin.getActiveNotifications())
          if (shown.channelId == silentChannelId) ?shown.id,
      ];
      if (ids.isNotEmpty) await AlarmLaunch.instance.ring(ids);
    } catch (e) {
      debugPrint('ReminderScheduler: ring failed (${e.runtimeType})');
    }
  }

  Timer? _alarmWatch;

  /// Android opens the app for one alarm only. Another medicine that falls due
  /// while the alarm screen is up is looked for here.
  void _watchForMoreAlarms() {
    if (!DoseAlarmController.instance.active) {
      _alarmWatch?.cancel();
      _alarmWatch = null;
      return;
    }
    _alarmWatch ??= Timer.periodic(const Duration(seconds: 3), (_) async {
      final more = await _onScreen(ringingOnly: true);
      if (DoseAlarmController.instance.active) {
        DoseAlarmController.instance.show(more);
      }
    });
  }

  /// Same path as the notification buttons, so it also works offline. The
  /// write is not waited for; throwing here means nothing was recorded.
  Future<void> _recordAlarmAnswer(AlarmRequest request, String action) async {
    if (request.doseId == testDoseId) return cancelForDose(testDoseId);
    await ReminderActionQueue.instance.enqueue(
      doseId: request.doseId,
      profileId: request.profileId,
      action: action,
      snoozeMinutes: action == 'snooze'
          ? ReminderActionQueue.snoozeMinutes
          : null,
    );
    try {
      await cancelForDose(request.doseId);
    } catch (e) {
      debugPrint('ReminderScheduler: cancel failed (${e.runtimeType})');
    }
    unawaited(_applyQueuedActions());
  }

  /// Removes only what is ringing; the quiet follow-ups still arrive.
  Future<void> _silenceRinging(Iterable<String> doseIds) async {
    try {
      final ids = doseIds.toSet();
      for (final shown in await _plugin.getActiveNotifications()) {
        final id = shown.id;
        if (id == null ||
            (shown.channelId != channelId &&
                shown.channelId != silentChannelId)) {
          continue;
        }
        for (final payload in await AlarmPayloadStore.read([id])) {
          if (ids.contains(AlarmRequest.parse(payload)?.doseId)) {
            await _plugin.cancel(id: id);
          }
        }
      }
    } catch (e) {
      debugPrint('ReminderScheduler: silence failed (${e.runtimeType})');
    }
  }

  Future<void> _handleAction(String action, String? payload) async {
    final target = _parsePayload(payload);
    if (target == null) return;
    if (target.doseId == testDoseId) return cancelForDose(testDoseId);

    await ReminderActionQueue.instance.enqueue(
      doseId: target.doseId,
      profileId: target.profileId,
      action: action,
      snoozeMinutes: action == 'snooze'
          ? ReminderActionQueue.snoozeMinutes
          : null,
    );
    await cancelForDose(target.doseId);
    await _applyQueuedActions();
  }

  /// Notification payload: {doseId, profileId}. The background isolate has
  /// no ProfileController, so the profile travels with the notification.
  static ({String doseId, String profileId})? _parsePayload(String? raw) {
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return (
        doseId: map['doseId'] as String,
        profileId: map['profileId'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  // ────────────────────────────────────────────────────────────
  // DEBUG HELPERS
  // ────────────────────────────────────────────────────────────

  /// Proof that notifications + action buttons work. Run with:
  ///   flutter run --dart-define=NOTIF_TEST=true
  /// One reminder, ten seconds from now, exactly as a real dose would ring.
  Future<void> sendTestReminder() async {
    if (!_initialized) await init();
    await cancelForDose(testDoseId);
    final now = DateTime.now();
    final at = now.add(const Duration(seconds: 10));
    final fake = Dose(
      id: testDoseId,
      profileId: 'test',
      medicationId: 'test',
      medName: _l10n.alarmTestName,
      doseLabel: '',
      scheduledAt: at,
      missDeadline: at.add(const Duration(minutes: 30)),
      createdAt: now,
    );
    final launches = <LaunchEntry>[];
    final mode = await _scheduleMode();
    final asAlarm = await AlarmStyle.isAlarm();
    await _scheduleOne(
      PlannedAlarm(dose: fake, index: 0, at: at),
      next: null,
      mode: mode,
      asAlarm: asAlarm,
      ownSound: await _useOwnSound(mode, asAlarm),
      launches: launches,
    );
    for (final entry in launches) {
      await AlarmLaunch.instance.addTest(entry);
    }
    final waiting = await _plugin.pendingNotificationRequests();
    if (!waiting.any((p) => p.id == _idFor(testDoseId))) {
      throw StateError('test reminder was not set');
    }
  }

  Future<void> scheduleTestNotification({int seconds = 10}) async {
    if (!_initialized) await init();
    final now = DateTime.now();
    final fake = Dose(
      id: '__test__',
      profileId: 'test',
      medicationId: 'test',
      medName: 'MedRemind test reminder',
      doseLabel: '1 tablet',
      scheduledAt: now.add(Duration(seconds: seconds)),
      missDeadline: now.add(const Duration(minutes: 30)),
      createdAt: now,
    );
    final mode = await _scheduleMode();
    final plan = DoseAlarmPlanner.plan(
      doses: [fake],
      now: now,
      escalationMinutes: _escalationMinutes,
      doseEnabled: true,
      maxAlarms: 10,
    );
    for (final alarm in plan) {
      await _scheduleOne(alarm, next: null, mode: mode, asAlarm: true);
    }
    debugPrint(
      'ReminderScheduler: ${plan.length} test alarm(s) from +${seconds}s '
      '(${mode.name})',
    );
  }

  /// Waiting alarms; their quiet follow-ups are not counted.
  Future<int> pendingCount() async =>
      (await _plugin.pendingNotificationRequests())
          .where((p) => !(p.payload?.contains('"quietAfter"') ?? false))
          .length;
}

/// Runs in a background isolate when a notification action is tapped.
/// Top-level + vm:entry-point is required by flutter_local_notifications.
///
/// No Firestore here: auth/profile state is unreliable in this isolate, so
/// the tap is queued and replayed when the app next opens or resumes.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  DartPluginRegistrant.ensureInitialized();

  final action = response.actionId;
  final target = ReminderScheduler._parsePayload(response.payload);
  if (action == null || target == null) return;
  if (target.doseId == ReminderScheduler.testDoseId) return;

  await ReminderActionQueue.instance.enqueue(
    doseId: target.doseId,
    profileId: target.profileId,
    action: action,
    snoozeMinutes: action == 'snooze'
        ? ReminderActionQueue.snoozeMinutes
        : null,
  );

  try {
    await ReminderScheduler.instance.cancelForDose(target.doseId);
  } catch (e) {
    // Cancelling is a nicety; the queued action is what matters.
    debugPrint('ReminderScheduler: background cancel failed: $e');
  }
  if (action == 'snooze') {
    await ReminderScheduler.instance.scheduleSnoozeNow(
      response.payload,
      ReminderActionQueue.snoozeMinutes,
    );
  }
  ReminderScheduler.announceAction();
}
