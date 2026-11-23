/// Small helpers for the Home screen.
library;

class HomeData {
  HomeData._();

  /// The part of the day, from the phone's clock; the screen turns it into
  /// "Good morning / afternoon / evening" in the app language.
  static String greetingBucket([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
