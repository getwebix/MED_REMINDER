import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/community/community_models.dart';
import 'package:med_remind_app/core/community/community_posts.dart';
import 'package:med_remind_app/features/community/community_compose_screen.dart';
import 'package:med_remind_app/features/community/community_group_screen.dart';
import 'package:med_remind_app/features/community/community_groups_list.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

import 'community_feed_test.dart' show FakeFeedStore, post, profile;
import 'community_posts_test.dart' show FakePostStore;

const _group = CommunityGroup(
  id: 'g1',
  name: 'Diabetes',
  description: 'About diabetes',
  order: 1,
);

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

/// A store whose writes never answer (no connection).
class _SilentStore extends FakePostStore {
  @override
  Future<String> createPost(
    String groupId, {
    required String authorId,
    required String body,
  }) => Completer<String>().future;
}

/// A screen with a button that opens the compose screen.
Widget _opener(CommunityPostActions actions) => _host(
  Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                CommunityComposeScreen(groupId: 'g1', actions: actions),
          ),
        ),
        child: const Text('open'),
      ),
    ),
  ),
);

void main() {
  testWidgets('a post with no answer is reported as unconfirmed', (t) async {
    final actions = CommunityPostActions(_SilentStore(), () async => 'me');
    await t.pumpWidget(
      _host(CommunityComposeScreen(groupId: 'g1', actions: actions)),
    );
    await t.enterText(find.byKey(const Key('compose-text')), 'hello there');
    await t.tap(find.byKey(const Key('compose-save')));
    await t.pump();
    await t.pump(const Duration(seconds: 11));
    await t.pump();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.communityPostUnconfirmed), findsOneWidget);
    expect(find.text('hello there'), findsOneWidget);
  });

  testWidgets('leaving with typed text asks first', (t) async {
    final actions = CommunityPostActions(FakePostStore(), () async => 'me');
    await t.pumpWidget(_opener(actions));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('compose-text')), 'draft');
    await t.pump();

    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('compose-keep')));
    await t.pumpAndSettle();
    expect(find.text('draft'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('compose-discard')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compose-text')), findsNothing);
  });

  testWidgets('leaving an empty post does not ask', (t) async {
    final actions = CommunityPostActions(FakePostStore(), () async => 'me');
    await t.pumpWidget(_opener(actions));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compose-text')), findsNothing);
  });

  testWidgets('a failed refresh keeps the posts and says so', (t) async {
    final store = FakeFeedStore()..profileMap['A'] = profile('A', 'calm_river');
    store.all.add(post(1));
    await t.pumpWidget(
      _host(CommunityGroupScreen(group: _group, store: store)),
    );
    await t.pumpAndSettle();

    store.failPosts = true;
    await t.fling(
      find.byKey(const Key('feed-list')),
      const Offset(0, 400),
      1000,
    );
    await t.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text('body 1'), findsOneWidget);
    expect(find.text(l10n.communityRefreshFailed), findsOneWidget);
  });

  testWidgets('one vote is singular', (t) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(l10n.communityVotesLabel(1), '1 vote');
    expect(l10n.communityVotesLabel(0), '0 votes');
    expect(l10n.communityVotesLabel(5), '5 votes');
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

        final store = FakeFeedStore()
          ..groupList = [_group]
          ..profileMap['A'] = profile('A', 'a_rather_long_pseudonym_1');
        store.all.add(post(1, votes: 12, edited: DateTime(2026, 11, 2)));

        await t.pumpWidget(
          _host(
            Scaffold(
              body: SingleChildScrollView(
                child: CommunityGroupsList(store: store),
              ),
            ),
            lang,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        await t.pumpWidget(
          _host(
            CommunityGroupScreen(
              key: UniqueKey(),
              group: _group,
              store: store,
            ),
            lang,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        final actions = CommunityPostActions(FakePostStore(), () async => 'me');
        await t.pumpWidget(
          _host(
            CommunityComposeScreen(
              key: UniqueKey(),
              groupId: 'g1',
              actions: actions,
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
