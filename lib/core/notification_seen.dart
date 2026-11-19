import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'notification_feed.dart';

/// Which Notifications this person has already looked at (per profile, on
/// this phone). The list itself is computed, not stored, so "new" means: an
/// item whose id is not in the seen set.
class NotificationSeen {
  const NotificationSeen();

  static const int maxKept = 300;

  String _key(String profileId) => 'notif_seen_v1_$profileId';

  Future<Set<String>> load(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(profileId));
      if (raw == null) return <String>{};
      return (jsonDecode(raw) as List).whereType<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _save(String profileId, Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = ids.toList();
      final kept = list.length > maxKept
          ? list.sublist(list.length - maxKept)
          : list;
      await prefs.setString(_key(profileId), jsonEncode(kept));
    } catch (_) {
      // Not saved: at worst the red dot comes back once.
    }
  }

  /// The person is looking at [items]: they are all seen now. Seen ids that
  /// are no longer in the list are dropped, so an item that goes away (stock
  /// refilled) and comes back later is new again.
  Future<void> markAllSeen(String profileId, Iterable<FeedItem> items) async {
    await _save(profileId, {for (final i in items) i.id});
  }

  /// How many of [items] are new. Also forgets seen ids that have gone.
  Future<int> unseenCount(String profileId, Iterable<FeedItem> items) async {
    final seen = await load(profileId);
    final current = {for (final i in items) i.id};
    final stillThere = seen.intersection(current);
    if (stillThere.length != seen.length) await _save(profileId, stillThere);
    return current.difference(stillThere).length;
  }
}
