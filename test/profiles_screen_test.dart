import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/profile/profiles_data.dart';
import 'package:med_remind_app/features/profile/profiles_screen.dart';
import 'package:med_remind_app/features/profile/profiles_source.dart';
import 'package:med_remind_app/models/profile.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeProfiles implements ProfilesSource {
  FakeProfiles(this.profiles);
  List<ManagedProfile> profiles;
  Object? streamError;
  Map<String, int?> counts = {};
  int watches = 0;
  final controller = StreamController<List<ManagedProfile>>.broadcast();

  @override
  Stream<List<ManagedProfile>> watch() {
    watches++;
    if (streamError != null) return Stream.error(streamError!);
    return Stream.value(profiles).asBroadcastStream();
  }

  @override
  Future<int?> activeMedicationCount(String profileId) async =>
      counts[profileId];

  Object? leaveError;
  final left = <String>[];

  @override
  Future<void> leave(String profileId) async {
    if (leaveError != null) throw leaveError!;
    left.add(profileId);
  }
}

const me = ManagedProfile(
  memberId: 'me',
  displayName: 'Hammad',
  isSelf: true,
  isOwner: true,
);
const mom = ManagedProfile(
  memberId: 'mom',
  displayName: 'Amina',
  isSelf: false,
  isOwner: true,
  relationship: 'Mother',
);
const sharedWithMe = ManagedProfile(
  memberId: 'dad',
  displayName: 'Bilal',
  isSelf: false,
  isOwner: false,
  relationship: 'Father',
);

Future<void> open(
  WidgetTester t,
  FakeProfiles fake, {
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
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('open'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ProfilesScreen(key: UniqueKey(), source: fake),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pumpAndSettle();
}

Finder f(String k) => find.byKey(Key(k));

void main() {
  profileMappingTests();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProfileController.instance.selectProfile(
      memberId: 'me',
      displayName: 'Hammad',
    );
  });

  testWidgets('lists the real profiles, marks the active one', (t) async {
    await open(t, FakeProfiles([me, mom]));
    expect(find.text('Hammad'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);
    expect(find.text('MANAGED PROFILES (2)'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Sarah'), findsNothing);
  });

  testWidgets('no made-up numbers: no 0% and no 0 medications', (t) async {
    await open(t, FakeProfiles([me, mom]));
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('0 '), findsNothing);
    expect(find.text('Self'), findsOneWidget);
    expect(find.text('Mother'), findsOneWidget);
  });

  testWidgets('the medicine count joins in when it is known', (t) async {
    final fake = FakeProfiles([me, mom])..counts = {'me': 3, 'mom': 1};
    await open(t, fake);
    expect(find.text('Self · 3 active medicines'), findsOneWidget);
    expect(find.text('Mother · 1 active medicine'), findsOneWidget);
  });

  testWidgets('an unreadable count is left out, not shown as 0', (t) async {
    final fake = FakeProfiles([mom])..counts = {'mom': null};
    await open(t, fake);
    expect(find.text('Mother'), findsOneWidget);
  });

  testWidgets('tapping another profile switches to it and says so', (t) async {
    await open(t, FakeProfiles([me, mom]));
    await t.tap(f('profile-card-mom'));
    await t.pumpAndSettle();
    expect(ProfileController.instance.memberId, 'mom');
    expect(ProfileController.instance.displayName, 'Amina');
    expect(find.byType(ProfilesScreen), findsNothing);
    expect(find.textContaining('Amina'), findsOneWidget);
  });

  testWidgets('tapping the active profile just closes the screen', (t) async {
    await open(t, FakeProfiles([me, mom]));
    await t.tap(f('profile-card-me'));
    await t.pumpAndSettle();
    expect(ProfileController.instance.memberId, 'me');
    expect(find.byType(ProfilesScreen), findsNothing);
  });

  testWidgets('only the owner gets a Permissions button', (t) async {
    await open(t, FakeProfiles([me, mom, sharedWithMe]));
    expect(f('profile-permissions-mom'), findsOneWidget);
    expect(f('profile-permissions-dad'), findsNothing);
    expect(find.byTooltip('Permissions for Amina'), findsOneWidget);
    expect(
      t.getSize(f('profile-permissions-mom')).height,
      greaterThanOrEqualTo(44),
    );
  });

  testWidgets('the active card says it is selected to a screen reader', (
    t,
  ) async {
    await open(t, FakeProfiles([me, mom]));
    final h = t.ensureSemantics();
    expect(
      t
          .getSemantics(f('profile-card-me'))
          .flagsCollection
          .isSelected
          .toString(),
      contains('isTrue'),
    );
    h.dispose();
  });

  testWidgets('a loading failure shows a message and retries', (t) async {
    final fake = FakeProfiles([me])..streamError = StateError('boom');
    await open(t, fake);
    expect(f('profiles-retry'), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);
    fake.streamError = null;
    await t.tap(f('profiles-retry'));
    await t.pumpAndSettle();
    expect(find.text('Hammad'), findsOneWidget);
  });

  testWidgets('no profiles: the empty state', (t) async {
    await open(t, FakeProfiles([]));
    expect(find.text('No profiles yet'), findsOneWidget);
  });

  group('Leaving a shared profile', () {
    testWidgets('only a shared profile (not mine, not own) has Leave', (
      t,
    ) async {
      await open(t, FakeProfiles([me, mom, sharedWithMe]));
      expect(f('profile-leave-dad'), findsOneWidget);
      expect(f('profile-leave-me'), findsNothing);
      expect(f('profile-leave-mom'), findsNothing);
      expect(find.byTooltip('Leave Bilal'), findsOneWidget);
      expect(
        t.getSize(f('profile-leave-dad')).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('asks first, then leaves and says so', (t) async {
      final fake = FakeProfiles([me, sharedWithMe]);
      await open(t, fake);
      await t.tap(f('profile-leave-dad'));
      await t.pumpAndSettle();
      await t.tap(f('profile-leave-cancel'));
      await t.pumpAndSettle();
      expect(fake.left, isEmpty);
      await t.tap(f('profile-leave-dad'));
      await t.pumpAndSettle();
      await t.tap(f('profile-leave-confirm'));
      await t.pumpAndSettle();
      expect(fake.left, ['dad']);
      expect(find.text('You left Bilal'), findsOneWidget);
    });

    testWidgets('leaving the profile on screen goes back to my own', (t) async {
      await ProfileController.instance.selectProfile(
        memberId: 'dad',
        displayName: 'Bilal',
      );
      final fake = FakeProfiles([me, sharedWithMe]);
      await open(t, fake);
      await t.tap(f('profile-leave-dad'));
      await t.pumpAndSettle();
      await t.tap(f('profile-leave-confirm'));
      await t.pumpAndSettle();
      expect(ProfileController.instance.memberId, 'me');
    });

    testWidgets('a failed leave says so plainly', (t) async {
      final fake = FakeProfiles([me, sharedWithMe])
        ..leaveError = StateError('boom');
      await open(t, fake);
      await t.tap(f('profile-leave-dad'));
      await t.pumpAndSettle();
      await t.tap(f('profile-leave-confirm'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not leave'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(fake.left, isEmpty);
    });
  });

  testWidgets('there is a way to join with a code', (t) async {
    await open(t, FakeProfiles([me]));
    expect(f('profiles-join'), findsOneWidget);
    expect(find.text('Join with a code'), findsOneWidget);
    expect(t.getSize(f('profiles-join')).height, greaterThanOrEqualTo(48));
  });

  testWidgets('no HIPAA claim and no fake sync chip', (t) async {
    await open(t, FakeProfiles([me]));
    expect(find.textContaining('HIPAA'), findsNothing);
    expect(find.textContaining('Caregiver Sync'), findsNothing);
    expect(find.textContaining('permissions you set'), findsOneWidget);
  });

  testWidgets('a relationship the app does not know is shown as stored', (
    t,
  ) async {
    const other = ManagedProfile(
      memberId: 'x',
      displayName: 'Zed',
      isSelf: false,
      isOwner: false,
      relationship: 'Neighbour',
    );
    await open(t, FakeProfiles([other]));
    expect(find.text('Neighbour'), findsOneWidget);
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          final fake = FakeProfiles([
            const ManagedProfile(
              memberId: 'me',
              displayName:
                  'A very long profile name that keeps going and going',
              isSelf: true,
              isOwner: true,
            ),
            mom,
          ])..counts = {'me': 12, 'mom': 1};
          await open(t, fake, locale: Locale(code), screen: Size(w, 1800));
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final fake = FakeProfiles([me, mom])..counts = {'me': 3, 'mom': 2};
      await open(t, fake, screen: const Size(320, 2600));
      expect(t.takeException(), isNull);
    });
  });
}

void profileMappingTests() {
  Profile make({
    required String owner,
    required ProfileKind kind,
    String? relationship,
  }) => Profile(
    id: 'p',
    ownerUid: owner,
    kind: kind,
    name: 'Amina',
    timezone: 'UTC',
    roles: {owner: 'owner'},
    memberUids: [owner],
    healthUids: [owner],
    permissions: const {},
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    relationship: relationship,
  );

  group('ManagedProfile.fromProfile', () {
    test('my own self profile is mine and owned', () {
      final m = ManagedProfile.fromProfile(
        make(owner: 'me', kind: ProfileKind.self),
        'me',
      );
      expect(m.isSelf, isTrue);
      expect(m.isOwner, isTrue);
    });

    test("someone else's self profile shared with me is NOT my own", () {
      final m = ManagedProfile.fromProfile(
        make(owner: 'other', kind: ProfileKind.self, relationship: 'Son'),
        'me',
      );
      expect(m.isSelf, isFalse);
      expect(m.isOwner, isFalse);
      expect(m.relationship, isNull);
    });

    test('a dependent I created is mine to manage but not "self"', () {
      final m = ManagedProfile.fromProfile(
        make(owner: 'me', kind: ProfileKind.dependent, relationship: 'Son'),
        'me',
      );
      expect(m.isSelf, isFalse);
      expect(m.isOwner, isTrue);
      expect(m.relationship, 'Son');
    });
  });
}
