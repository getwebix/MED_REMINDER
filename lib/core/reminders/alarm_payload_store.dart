import 'package:shared_preferences/shared_preferences.dart';

/// Android does not give back the payload of a notification that is on screen,
/// so the app remembers it by notification id.
class AlarmPayloadStore {
  const AlarmPayloadStore._();

  static const String _prefix = 'alarm_payload_';

  static Future<void> save(int id, String payload) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$id', payload);
  }

  static Future<List<String>> read(Iterable<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    return [for (final id in ids) ?prefs.getString('$_prefix$id')];
  }

  /// Forgets everything except [ids]. With none, forgets all.
  static Future<void> keepOnly(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final keep = {for (final id in ids) '$_prefix$id'};
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(_prefix) && !keep.contains(key)) {
        await prefs.remove(key);
      }
    }
  }
}
