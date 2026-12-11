/// What the phone must allow so a dose reminder rings on time (Android 12-16,
/// iOS). Pure model: the platform part is `ReminderPermissionService`.
enum ReminderStep {
  /// Show notifications at all (Android 13+ runtime permission, iOS prompt).
  notifications,

  /// Do Not Disturb is on "Total silence": Android then blocks alarms and
  /// notifications alike. Only the person can change it.
  silence,

  /// "Alarms & reminders" (Android 12+; off by default from Android 14):
  /// without it alarms are inexact and can be minutes late.
  exactAlarms,

  /// Android 14+ "Full screen notifications": without it an alarm cannot open
  /// over the lock screen.
  fullScreen,

  /// "Display over other apps": lets the alarm open on top of the app in use.
  /// Without it only the notification appears there.
  overlay,

  /// Xiaomi, Redmi, Poco: the phone's own "Show on Lock screen" and "Display
  /// pop-up windows while running in the background" switches. Offered while
  /// they are off; where they cannot be read, until the page was opened once.
  lockScreen,

  /// Not restricted by battery saving / Doze.
  battery,

  /// The vendor's own "autostart / background" page (Xiaomi, Oppo, Vivo,
  /// Huawei, Samsung...). It cannot be read back, so it is shown once as a tip.
  autostart,
}

class ReminderReadiness {
  const ReminderReadiness({
    required this.notifications,
    required this.exactAlarms,
    required this.batteryUnrestricted,
    this.manufacturer = '',
    this.autostartShown = false,
    this.fullScreen,
    this.totalSilence = false,
    this.overlay,
    this.lockScreenShown = false,
    this.xiaomiPopups,
  });

  /// Xiaomi's lock screen and background pop-up switches, as read from the
  /// phone. Null where they cannot be read: then the page is offered once.
  final bool? xiaomiPopups;

  /// The Xiaomi lock screen page was already opened on this phone.
  final bool lockScreenShown;

  static const Set<String> xiaomiMakers = {'xiaomi', 'redmi', 'poco'};

  /// These phones keep an alarm off a locked screen until the person allows it.
  bool get needsLockScreenTip =>
      xiaomiMakers.contains(manufacturer) &&
      (xiaomiPopups == null ? !lockScreenShown : !xiaomiPopups!);

  /// Null when it does not matter (notification only, or not Android).
  final bool? overlay;

  /// Null when it does not matter: reminders are set to notification only, or
  /// this is not Android.
  final bool? fullScreen;

  /// Do Not Disturb is set to "Total silence".
  final bool totalSilence;

  final bool notifications;
  final bool exactAlarms;
  final bool batteryUnrestricted;

  /// Lower case, e.g. "xiaomi", "samsung", "google".
  final String manufacturer;

  /// The autostart tip was already shown on this phone.
  final bool autostartShown;

  /// Makers whose battery managers kill background alarms.
  static const Set<String> aggressiveMakers = {
    'xiaomi',
    'redmi',
    'poco',
    'oppo',
    'realme',
    'oneplus',
    'vivo',
    'iqoo',
    'huawei',
    'honor',
    'samsung',
    'asus',
    'tecno',
    'infinix',
    'itel',
    'transsion',
  };

  bool get needsAutostartTip =>
      !autostartShown && aggressiveMakers.contains(manufacturer);

  /// Steps still to do, most important first.
  List<ReminderStep> get missing => [
    if (!notifications) ReminderStep.notifications,
    if (totalSilence) ReminderStep.silence,
    if (!exactAlarms) ReminderStep.exactAlarms,
    if (fullScreen == false) ReminderStep.fullScreen,
    if (overlay == false) ReminderStep.overlay,
    if (needsLockScreenTip) ReminderStep.lockScreen,
    if (!batteryUnrestricted) ReminderStep.battery,
    if (needsAutostartTip) ReminderStep.autostart,
  ];

  /// Everything that CAN be checked is fine (the autostart tip does not count:
  /// it is advice, not a state).
  bool get allGood =>
      notifications &&
      !totalSilence &&
      exactAlarms &&
      batteryUnrestricted &&
      fullScreen != false &&
      overlay != false &&
      !needsLockScreenTip;

  /// Reminders will not ring at all.
  bool get blocked => !notifications || totalSilence;

  /// Reminders may ring late or not at all.
  bool get atRisk => !allGood;

  ReminderStep? get next => missing.isEmpty ? null : missing.first;
}
