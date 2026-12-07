import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/community/community_feed.dart';
import 'package:med_remind_app/core/community/community_posts.dart';
import 'package:med_remind_app/core/community/community_safety.dart';
import 'package:med_remind_app/features/community/community_blocked_screen.dart';
import 'package:med_remind_app/features/community/community_post_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

import 'community_feed_test.dart' show FakeFeedStore, post, profile;
import 'community_posts_test.dart' show FakePostStore;

Widget _host(Widget child, [String lang = 'en']) => MaterialApp(
  locale: Locale(lang),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

class _Blocks implements CommunityBlockStore {
  bool fail = false;
  final Set<String> ids = {};

  @override
  Future<Set<String>> all() async {
    if (fail) throw Exception('offline');
    return {...ids};
  }

  @override
  Future<void> block(String cpid) async => ids.add(cpid);

  @override
  Future<void> unblock(String cpid) async => ids.remove(cpid);
}

class _Reports implements CommunityReportStore {
  @override
  Future<void> create(String id, Map<String, dynamic> data) async {}
}

CommunitySafety _safety(_Blocks blocks) => CommunitySafety(
  reports: CommunityReportActions(_Reports(), () async => 'me'),
  blocks: CommunityBlocksController(blocks, () async => 'me'),
);

/// A store where a new comment never gets an answer.
class _SilentStore extends FakePostStore {
  @override
  Future<String> createComment(
    String groupId,
    String postId, {
    required String authorId,
    required String body,
  }) => Completer<String>().future;
}

CommunityPostScreen _screen(FakePostStore store, {String myId = 'me'}) {
  store.posts['g1/p1'] = post(1);
  return CommunityPostScreen(
    item: CommunityFeedItem(post(1), profile('A', 'a_long_pseudonym_here')),
    feedStore: FakeFeedStore(),
    postStore: store,
    actions: CommunityPostActions(store, () async => myId),
    myId: myId,
    safety: _safety(_Blocks()),
  );
}

void main() {
  late AppLocalizations en;
  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('a comment with no answer is reported as unconfirmed', (t) async {
    await t.pumpWidget(_host(_screen(_SilentStore())));
    await t.pump();
    await t.enterText(find.byKey(const Key('comment-input')), 'hello');
    await t.tap(find.byKey(const Key('comment-send')));
    await t.pump();
    await t.pump(const Duration(seconds: 11));
    await t.pump();
    expect(find.text(en.communityCommentUnconfirmed), findsOneWidget);
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('leaving with a half-written comment asks first', (t) async {
    await t.pumpWidget(
      _host(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => _screen(FakePostStore())),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('comment-input')), 'draft');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('compose-keep')));
    await t.pumpAndSettle();
    expect(find.text('draft'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('compose-discard')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('comment-input')), findsNothing);
  });

  testWidgets('an unread block list is not shown as empty', (t) async {
    final blocks = _Blocks()..fail = true;
    await t.pumpWidget(
      _host(
        CommunityBlockedScreen(
          safety: _safety(blocks),
          feedStore: FakeFeedStore(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('blocked-empty')), findsNothing);
    expect(find.byKey(const Key('blocked-retry')), findsOneWidget);
    blocks.fail = false;
    await t.tap(find.byKey(const Key('blocked-retry')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('blocked-empty')), findsOneWidget);
  });

  for (final lang in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (768.0, 1.0),
      (320.0, 1.6),
    ]) {
      testWidgets('layout $lang ${width.toInt()} x$scale', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 700);
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

        final store = FakePostStore();
        await store.createComment('g1', 'p1', authorId: 'B', body: 'a comment');
        await t.pumpWidget(_host(_screen(store), lang));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('post-gone')), findsNothing);
        expect(find.byKey(const Key('comment-input')), findsOneWidget);

        final blocks = _Blocks()..ids.add('A');
        final feed = FakeFeedStore()
          ..profileMap['A'] = profile('A', 'a_long_pseudonym_here');
        await t.pumpWidget(
          _host(
            CommunityBlockedScreen(
              key: UniqueKey(),
              safety: _safety(blocks),
              feedStore: feed,
            ),
            lang,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
