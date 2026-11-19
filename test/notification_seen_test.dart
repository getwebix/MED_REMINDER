import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/notification_feed.dart';
import 'package:med_remind_app/core/notification_seen.dart';
import 'package:shared_preferences/shared_preferences.dart';

FeedItem item(String id) => FeedItem(
  id: id,
  category: FeedCategory.app,
  kind: FeedKind.missedDose,
  level: FeedLevel.urgent,
  at: DateTime(2026, 11, 19),
);

void main() {
  const seen = NotificationSeen();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing looked at yet: every item is new', () async {
    expect(await seen.unseenCount('p', [item('a'), item('b')]), 2);
  });

  test('no items: nothing is new', () async {
    expect(await seen.unseenCount('p', const []), 0);
  });

  test('after looking at the list nothing is new', () async {
    final items = [item('a'), item('b')];
    await seen.markAllSeen('p', items);
    expect(await seen.unseenCount('p', items), 0);
  });

  test('only the items that arrived later are new', () async {
    await seen.markAllSeen('p', [item('a')]);
    expect(await seen.unseenCount('p', [item('a'), item('b')]), 1);
  });

  test('each profile has its own seen list', () async {
    await seen.markAllSeen('p1', [item('a')]);
    expect(await seen.unseenCount('p2', [item('a')]), 1);
  });

  test('an item that went away and came back is new again', () async {
    await seen.markAllSeen('p', [item('low_m')]);
    expect(await seen.unseenCount('p', const []), 0); // refilled: gone
    expect(await seen.unseenCount('p', [item('low_m')]), 1); // low again
  });

  test('the seen list is kept (survives a new object)', () async {
    await seen.markAllSeen('p', [item('a')]);
    expect(await const NotificationSeen().unseenCount('p', [item('a')]), 0);
  });

  test('a damaged saved value is ignored, not a crash', () async {
    SharedPreferences.setMockInitialValues({'notif_seen_v1_p': '{not json'});
    expect(await seen.unseenCount('p', [item('a')]), 1);
  });

  test('the saved list does not grow without limit', () async {
    final many = [for (var i = 0; i < 500; i++) item('x$i')];
    await seen.markAllSeen('p', many);
    final kept = await seen.load('p');
    expect(kept.length, NotificationSeen.maxKept);
  });
}
