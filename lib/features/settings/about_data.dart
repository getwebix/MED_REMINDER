/// What the About screen lists (stable ids; the words come from the app
/// language).
library;

class AboutData {
  AboutData._();

  /// Legal document rows (display order).
  static const List<String> legalDocIds = ['terms', 'privacy', 'licenses'];

  /// Credits rows (display order).
  static const List<String> creditIds = ['design', 'drugData', 'icons'];
}
