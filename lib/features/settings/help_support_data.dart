/// Fixed values of the Help & Support screen. The text shown is in the ARB
/// files, found by these ids.
library;

class HelpSupportData {
  HelpSupportData._();

  /// FAQ items — stable localization ids (order = screen order).
  static const List<String> faqIds = [
    'doseTime',
    'reminder',
    'caregiverAlerts',
    'addMember',
  ];

  /// Support email (contact channels).
  static const String supportEmail = 'support@medremind.app';

  /// Subject line of the prefilled support email.
  static String emailSubject(String version) =>
      'MedRemind Support Request (v$version)';
}
