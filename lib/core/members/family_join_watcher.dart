import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../locale/locale_controller.dart';
import '../notification_privacy.dart';

/// Tells a profile's owner when someone joined it with an invite code.
///
/// There is no server function on the Spark plan, so the owner's own app
/// watches the profiles it owns: a new person in `memberUids` gives a
/// notification ("Ali joined Mother's profile"). It works while the app runs,
/// and catches up when it is opened again. The first look on a phone only
/// remembers who is there (no notifications for old joins).
class FamilyJoinWatcher {
  FamilyJoinWatcher._();

  static final FamilyJoinWatcher instance = FamilyJoinWatcher._();

  static const String channelId = 'family_updates';
  static const String _keyPrefix = 'family_known_members_v1_';

  StreamSubscription<User?>? _auth;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _profiles;
  String? _uid;
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Pure: people in [now] that [known] did not have, per profile. A profile
  /// [known] has never seen gives nobody (it is only remembered).
  static Map<String, List<String>> joined({
    required Map<String, List<String>> known,
    required Map<String, List<String>> now,
  }) {
    final out = <String, List<String>>{};
    now.forEach((profileId, members) {
      final before = known[profileId];
      if (before == null) return;
      final fresh = members.where((m) => !before.contains(m)).toList();
      if (fresh.isNotEmpty) out[profileId] = fresh;
    });
    return out;
  }

  void start() {
    _auth ??= FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user?.uid == _uid) return;
      _uid = user?.uid;
      _profiles?.cancel();
      _profiles = null;
      if (user == null) return;
      final uid = user.uid;
      _profiles = FirebaseFirestore.instance
          .collection('profiles')
          .where('memberUids', arrayContains: uid)
          .snapshots()
          .listen(
            (snap) => unawaited(_check(uid, snap)),
            onError: (Object e) =>
                debugPrint('FamilyJoinWatcher: ${e.runtimeType}'),
          );
    });
  }

  Future<void> _check(
    String uid,
    QuerySnapshot<Map<String, dynamic>> snap,
  ) async {
    // Only what the server confirmed (not this phone's own pending writes).
    if (snap.metadata.hasPendingWrites) return;
    final now = <String, List<String>>{};
    final names = <String, String>{};
    for (final doc in snap.docs) {
      final data = doc.data();
      if (data['ownerUid'] != uid || data['archivedAt'] != null) continue;
      final members = List<String>.from(data['memberUids'] as List? ?? [])
        ..remove(uid);
      now[doc.id] = members;
      names[doc.id] = (data['name'] as String?)?.trim() ?? '';
    }

    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$uid';
    final known = <String, List<String>>{};
    final raw = prefs.getString(key);
    if (raw != null) {
      try {
        (jsonDecode(raw) as Map<String, dynamic>).forEach(
          (k, v) => known[k] = List<String>.from(v as List),
        );
      } catch (_) {}
    }
    final fresh = joined(known: known, now: now);
    await prefs.setString(key, jsonEncode(now));
    if (uid != _uid) return;

    for (final entry in fresh.entries) {
      for (final member in entry.value) {
        await _notify(entry.key, names[entry.key] ?? '', member);
      }
    }
  }

  Future<void> _notify(
    String profileId,
    String profileName,
    String member,
  ) async {
    var person = '';
    try {
      final claim = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(profileId)
          .collection('inviteClaims')
          .doc(member)
          .get();
      person = (claim.data()?['displayName'] as String?)?.trim() ?? '';
    } catch (_) {}

    final l10n = lookupAppLocalizations(LocaleController.instance.locale);
    final who = person.isEmpty ? l10n.familySomeone : person;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              channelId,
              l10n.familyChannelName,
              description: l10n.familyChannelDesc,
              importance: Importance.defaultImportance,
            ),
          );
      await _plugin.show(
        id: (profileId + member).hashCode & 0x3fffffff,
        title: l10n.familyJoinedTitle,
        body: l10n.familyJoinedBody(who, profileName),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            l10n.familyChannelName,
            channelDescription: l10n.familyChannelDesc,
            icon: 'ic_stat_medication',
            visibility: NotificationPrivacy.instance.hideNames
                ? NotificationVisibility.private
                : NotificationVisibility.public,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint(
        'FamilyJoinWatcher: notification not shown (${e.runtimeType})',
      );
    }
  }
}
