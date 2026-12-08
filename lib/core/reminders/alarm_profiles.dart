import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A profile this account can see, as far as reminders care.
class AlarmProfile {
  const AlarmProfile({
    required this.id,
    required this.name,
    required this.own,
    required this.canLog,
  });

  final String id;
  final String name;

  /// Made by this account.
  final bool own;

  /// May record doses; without this a reminder could not be answered.
  final bool canLog;

  /// Null for archived profiles.
  static AlarmProfile? fromData(
    String id,
    Map<String, dynamic> data,
    String uid,
  ) {
    if (data['archivedAt'] != null) return null;
    final own = data['ownerUid'] == uid;
    final role = (data['roles'] as Map?)?[uid];
    final allowed = (data['permissions'] as Map?)?[uid];
    return AlarmProfile(
      id: id,
      name: (data['name'] as String?)?.trim() ?? '',
      own: own,
      canLog:
          own ||
          (role == 'caregiver' &&
              allowed is Map &&
              allowed['logDoses'] == true),
    );
  }
}

/// Whose medicines ring on this phone: every profile the account made itself,
/// and a shared one only after the person switched it on here.
class AlarmProfiles {
  const AlarmProfiles._();

  static String _key(String uid) => 'alarm_shared_profiles_$uid';

  static List<AlarmProfile> ringing(
    Iterable<AlarmProfile> profiles,
    Set<String> sharedOn,
  ) => [
    for (final p in profiles)
      if (p.own || (p.canLog && sharedOn.contains(p.id))) p,
  ];

  /// Throws when the profiles cannot be read at all.
  static Future<List<AlarmProfile>> load(String uid) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('profiles')
        .where('memberUids', arrayContains: uid)
        .get();
    return [
      for (final doc in snapshot.docs)
        ?AlarmProfile.fromData(doc.id, doc.data(), uid),
    ];
  }

  static Future<Set<String>> sharedOn(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {...?prefs.getStringList(_key(uid))};
    } catch (e) {
      debugPrint('AlarmProfiles: choice not read (${e.runtimeType})');
      return {};
    }
  }

  static Future<void> setShared(String uid, String profileId, bool on) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = {...?prefs.getStringList(_key(uid))};
    on ? ids.add(profileId) : ids.remove(profileId);
    await prefs.setStringList(_key(uid), ids.toList());
  }
}
