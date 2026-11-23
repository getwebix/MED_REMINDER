/// What the Data Export screen lists as included (stable ids; the words come
/// from the app language).
library;

class DataExportData {
  DataExportData._();

  /// Included modules (display order).
  static const List<String> includedModules = [
    'profiles',
    'doses',
    'vitals',
    'prescribers',
  ];
}
