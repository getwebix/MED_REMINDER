import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/notification_feed.dart';
import '../core/notification_seen.dart';
import '../features/home/notification_loader.dart';
import '../features/home/notification_sources.dart';
import '../features/home/notifications_inbox_screen.dart';
import '../l10n/app_localizations.dart';

/// The bell in a screen's header: opens the Notifications of [profileId], and
/// shows a red dot only while there are notifications the person has not
/// looked at yet.
///
/// The dot is worked out from the same list the Notifications screen shows
/// ([loadFeed]) and what was already seen ([NotificationSeen]). It is checked
/// when the bell appears, when the profile changes, after the list is closed
/// and every few minutes (a handful of small reads, not a live listener). A
/// failed check leaves the dot as it was.
class NotificationBell extends StatefulWidget {
  const NotificationBell({
    super.key,
    required this.profileId,
    this.initialCategory = FeedCategory.app,
    this.unseenNotifications,
    this.bellKey = const Key('notification-bell'),
    this.dotKey = const Key('notification-bell-dot'),
    this.checkEvery = const Duration(minutes: 10),
  });

  /// The profile whose notifications are shown (null or empty: the bell does
  /// nothing and shows no dot).
  final String? profileId;

  /// The chip the list opens on.
  final FeedCategory initialCategory;

  /// How many notifications of a profile are new (null = the real feed).
  final Future<int> Function(String profileId)? unseenNotifications;

  final Key bellKey;
  final Key dotKey;

  /// How often the dot is checked again while the screen stays open.
  final Duration checkEvery;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  Timer? _timer;
  int _unseen = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.checkEvery, (_) => _refresh());
    _refresh();
  }

  @override
  void didUpdateWidget(NotificationBell old) {
    super.didUpdateWidget(old);
    if (old.profileId != widget.profileId) {
      _unseen = 0;
      _refresh();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<int> _count(String profileId) async {
    final custom = widget.unseenNotifications;
    if (custom != null) return custom(profileId);
    final load = await loadFeed(
      NotificationSources.firestore(),
      profileId,
      DateTime.now(),
    );
    return const NotificationSeen().unseenCount(profileId, load.items);
  }

  Future<void> _refresh() async {
    final id = widget.profileId;
    if (id == null || id.isEmpty) return;
    final generation = ++_generation;
    int count;
    try {
      count = await _count(id);
    } catch (_) {
      return;
    }
    if (!mounted || generation != _generation || id != widget.profileId) {
      return;
    }
    if (count != _unseen) setState(() => _unseen = count);
  }

  Future<void> _open() async {
    final id = widget.profileId;
    if (id == null || id.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsInboxScreen(
          profileId: id,
          initial: widget.initialCategory,
        ),
      ),
    );
    // Back from the list: what was just looked at is no longer new.
    if (mounted) unawaited(_refresh());
  }

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).inboxBellLabel;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: _unseen > 0 ? '$label ($_unseen)' : label,
        excludeSemantics: true,
        child: InkResponse(
          key: widget.bellKey,
          onTap: _open,
          radius: 24,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
                if (_unseen > 0)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Container(
                      key: widget.dotKey,
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.notificationDot,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
