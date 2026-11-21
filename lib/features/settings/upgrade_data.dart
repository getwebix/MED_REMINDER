/// The fixed parts of the Upgrade screen: which plans and which features it
/// lists. Words come from the app language (ARB); prices come from the store.
library;

class UpgradeData {
  UpgradeData._();

  /// "What you'll unlock" feature ids (display order).
  static const List<String> unlockIds = [
    'interactions',
    'refills',
    'reports',
    'family',
  ];

  /// Plan ids (display order).
  static const List<String> planIds = ['solo', 'family'];

  /// The plan selected when none is given.
  static const String defaultPlanId = 'solo';
}
