import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/community/community_models.dart';
import 'package:med_remind_app/core/community/community_profile_controller.dart';
import 'package:med_remind_app/core/community/community_safety.dart';
import 'package:med_remind_app/core/services/community_session.dart';
import 'package:med_remind_app/features/community/community_gate_screen.dart';
import 'package:med_remind_app/features/community/community_profile_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class MemStore implements CommunityProfileStore {
  String? myId;
  final profiles = <String, CommunityProfile>{};
  bool failRead = false;
  bool failCreate = false;

  @override
  Future<String?> readMyProfileId() async {
    if (failRead) throw StateError('offline');
    return myId;
  }

  @override
  Future<void> saveMyProfileId(String id) async => myId = id;

  @override
  Future<CommunityProfile?> readProfile(String id) async => profiles[id];

  @override
  Future<void> createProfile(
    String id, {
    required String pseudonym,
    required String avatar,
    required String bio,
  }) async {
    if (failCreate) throw StateError('boom');
    profiles[id] = CommunityProfile(
      id: id,
      pseudonym: pseudonym,
      avatar: avatar,
      bio: bio,
      createdAt: DateTime(2026, 11, 1),
    );
  }

  @override
  Future<void> updateProfile(
    String id, {
    required String pseudonym,
    required String avatar,
    required String bio,
  }) async {
    profiles[id] = CommunityProfile(
      id: id,
      pseudonym: pseudonym,
      avatar: avatar,
      bio: bio,
      createdAt: profiles[id]!.createdAt,
    );
  }
}

Future<void> pumpScreen(
  WidgetTester t,
  Widget child, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1600),
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  group('Create form', () {
    testWidgets('shows the privacy note AND the community rules', (t) async {
      final c = CommunityProfileController(MemStore());
      await pumpScreen(t, CommunityProfileScreen(controller: c));
      expect(find.textContaining('This name is public'), findsOneWidget);
      expect(f('community-rules'), findsOneWidget);
      expect(find.textContaining('Be kind'), findsOneWidget);
    });

    testWidgets('editing does not repeat the rules', (t) async {
      final c = CommunityProfileController(MemStore());
      await pumpScreen(
        t,
        CommunityProfileScreen(
          controller: c,
          existing: CommunityProfile(
            id: 'x',
            pseudonym: 'calm_river',
            avatar: 'a1',
            bio: '',
            createdAt: DateTime(2026),
          ),
        ),
      );
      expect(f('community-rules'), findsNothing);
    });

    testWidgets('avatars are 48 px+ buttons that say which is chosen', (
      t,
    ) async {
      final c = CommunityProfileController(MemStore());
      await pumpScreen(t, CommunityProfileScreen(controller: c));
      final h = t.ensureSemantics();
      await t.ensureVisible(f('community-avatar-a3'));
      await t.tap(f('community-avatar-a3'));
      await t.pump();
      final node = t.getSemantics(f('community-avatar-a3'));
      expect(node.label, 'Avatar 3');
      expect(node.flagsCollection.isSelected.toString(), contains('isTrue'));
      expect(
        t
            .getSemantics(f('community-avatar-a2'))
            .flagsCollection
            .isSelected
            .toString(),
        isNot(contains('isTrue')),
      );
      expect(
        t.getSize(f('community-avatar-a3')).height,
        greaterThanOrEqualTo(48),
      );
      h.dispose();
    });

    testWidgets('a failed save says so plainly and keeps what was typed', (
      t,
    ) async {
      final store = MemStore()..failCreate = true;
      final c = CommunityProfileController(store);
      await pumpScreen(t, CommunityProfileScreen(controller: c));
      await t.enterText(f('community-name'), 'calm_river');
      await t.tap(f('community-save'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not save'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(
        t.widget<TextField>(f('community-name')).controller!.text,
        'calm_river',
      );
    });
  });

  group('Gate', () {
    testWidgets('cannot open: says so and retries', (t) async {
      final store = MemStore()..failRead = true;
      final c = CommunityProfileController(store);
      await pumpScreen(
        t,
        CommunityGateScreen(controller: c, moderatorCheck: () async => false),
      );
      expect(f('community-retry'), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
    });
  });

  group('Another account on the same phone', () {
    test('clear() forgets the profile and the block list', () {
      final store = MemStore()
        ..myId = 'p1'
        ..profiles['p1'] = CommunityProfile(
          id: 'p1',
          pseudonym: 'calm_river',
          avatar: 'a1',
          bio: '',
          createdAt: DateTime(2026),
        );
      final profile = CommunityProfileController(store);
      profile.profile.value = store.profiles['p1'];
      final blocks = CommunityBlocksController(_NoBlocks(), () async => 'p1');
      CommunitySession.clear(profile: profile, blocks: blocks);
      expect(profile.profile.value, isNull);
      expect(blocks.ids, isEmpty);
      expect(blocks.isLoaded, isFalse);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w: create form fits', (t) async {
          final c = CommunityProfileController(MemStore());
          await pumpScreen(
            t,
            CommunityProfileScreen(controller: c),
            locale: Locale(code),
            screen: Size(w, 1800),
          );
          expect(t.takeException(), isNull);
          await t.tap(f('community-save'));
          await t.pump();
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final c = CommunityProfileController(MemStore());
      await pumpScreen(
        t,
        CommunityProfileScreen(controller: c),
        screen: const Size(320, 2600),
      );
      expect(t.takeException(), isNull);
    });
  });
}

class _NoBlocks implements CommunityBlockStore {
  @override
  Future<Set<String>> all() async => {};

  @override
  Future<void> block(String cpid) async {}

  @override
  Future<void> unblock(String cpid) async {}
}
