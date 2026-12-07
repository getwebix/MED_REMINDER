import 'package:shared_preferences/shared_preferences.dart';

/// Whether this phone has already been through the welcome slides (or has had
/// someone signed in). The first time shows the slides and Create Account;
/// after that a signed-out person starts at Log In.
class WelcomeSeen {
  WelcomeSeen._();

  static const String _key = 'welcome_seen';

  static Future<void> mark() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {
      // Without the mark the slides are simply shown again.
    }
  }

  static Future<bool> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }
}
