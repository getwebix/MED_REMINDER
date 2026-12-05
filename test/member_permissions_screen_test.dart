import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/invites/family_invite.dart';
import 'package:med_remind_app/core/invites/member_access.dart';
import 'package:med_remind_app/features/profile/member_permissions_screen.dart';
import 'package:med_remind_app/features/profile/permissions_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakePermissions implements PermissionsSource {
  FakePermissions({this.owner = true, List<MemberAccess>? members})
    : members = members ?? [bilal, sara];
  bool owner;
  List<MemberAccess> members;
  Object? loadError;
  Object? saveError;
  Object? removeError;
  bool missing = false;
  final saved = <MemberAccess>[];
  final removed = <String>[];

  @override
  Future<ProfileAccess?> load(String profileId) async {
    if (loadError != null) throw loadError!;
    if (missing) return null;
    return ProfileAccess(
      profileName: 'Amina',
      isOwner: owner,
      members: members,
    );
  }

  @override
  Future<void> save(String profileId, MemberAccess member) async {
    if (saveError != null) throw saveError!;
    saved.add(member);
    members = [
      for (final m in members)
        if (m.uid == member.uid) member else m,
    ];
  }

  @override
  Future<void> remove(String profileId, String uid) async {
    if (removeError != null) throw removeError!;
    removed.add(uid);
    members = members.where((m) => m.uid != uid).toList();
  }
}

final bilal = MemberAccess(
  uid: 'u1',
  name: 'Bilal',
  role: InviteRole.caregiver,
  editMedications: true,
  logDoses: true,
  health: true,
  joinedAt: DateTime(2026, 11, 20),
);
final sara = MemberAccess(
  uid: 'u2',
  name: '',
  role: InviteRole.viewer,
  editMedications: false,
  logDoses: false,
  health: false,
);

Future<void> open(
  WidgetTester t,
  FakePermissions fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 2000),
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
                  builder: (_) => MemberPermissionsScreen(
                    key: UniqueKey(),
                    profileId: 'p1',
                    profileName: 'Amina',
                    source: fake,
                  ),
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

Future<void> tapKey(WidgetTester t, String k) async {
  await t.ensureVisible(f(k));
  await t.pumpAndSettle();
  await t.tap(f(k));
  await t.pumpAndSettle();
}

void main() {
  group('MemberAccess', () {
    test('a viewer is read-only whatever the flags say', () {
      final m = bilal.copyWith(role: InviteRole.viewer).normalized();
      expect(m.editMedications, isFalse);
      expect(m.logDoses, isFalse);
      expect(m.health, isTrue);
    });

    test('same access ignores the flags a viewer cannot use', () {
      final a = bilal.copyWith(role: InviteRole.viewer);
      final b = bilal.copyWith(
        role: InviteRole.viewer,
        editMedications: false,
        logDoses: false,
      );
      expect(a.sameAccessAs(b), isTrue);
      expect(bilal.sameAccessAs(b), isFalse);
    });

    test('is read from the profile maps, damaged data reads as read-only', () {
      final m = MemberAccess.fromProfile(
        uid: 'x',
        roles: {'x': 'weird'},
        permissions: {'x': 'nonsense'},
        healthUids: const [],
      );
      expect(m.role, InviteRole.viewer);
      expect(m.editMedications, isFalse);
      final c = MemberAccess.fromProfile(
        uid: 'x',
        roles: {'x': 'caregiver'},
        permissions: {
          'x': {'editMedications': true, 'logDoses': false},
        },
        healthUids: const ['x'],
      );
      expect(c.role, InviteRole.caregiver);
      expect(c.editMedications, isTrue);
      expect(c.logDoses, isFalse);
      expect(c.health, isTrue);
    });
  });

  group('The list', () {
    testWidgets('shows who has access and what each may do', (t) async {
      await open(t, FakePermissions());
      expect(find.text('People who have access to Amina'), findsOneWidget);
      expect(find.text('Bilal'), findsOneWidget);
      expect(find.text('Member'), findsOneWidget); // no name known
      expect(
        t.widget<Text>(f('member-summary-u1')).data,
        'Add and change medicines · Record doses taken or skipped · '
        'See health data (vitals, symptoms, doctors)',
      );
      expect(t.widget<Text>(f('member-summary-u2')).data, 'Read-only');
      expect(find.text('Joined Nov 20, 2026'), findsOneWidget);
    });

    testWidgets('nobody yet: says so and offers to invite', (t) async {
      await open(t, FakePermissions(members: []));
      expect(f('permissions-empty'), findsOneWidget);
      expect(find.textContaining('Nobody else has access'), findsOneWidget);
      expect(f('permissions-invite'), findsOneWidget);
    });

    testWidgets('someone who is not the owner is told, and sees nobody', (
      t,
    ) async {
      await open(t, FakePermissions(owner: false));
      expect(f('permissions-not-owner'), findsOneWidget);
      expect(find.text('Bilal'), findsNothing);
    });

    testWidgets('a load failure says so and retries', (t) async {
      final fake = FakePermissions()..loadError = StateError('boom');
      await open(t, fake);
      expect(f('permissions-failed'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      fake.loadError = null;
      await t.tap(f('permissions-retry'));
      await t.pumpAndSettle();
      expect(find.text('Bilal'), findsOneWidget);
    });

    testWidgets('a profile that is gone shows the same message', (t) async {
      await open(t, FakePermissions()..missing = true);
      expect(f('permissions-failed'), findsOneWidget);
    });
  });

  group('Changing access', () {
    testWidgets('a role change is saved and the list shows it', (t) async {
      final fake = FakePermissions();
      await open(t, fake);
      await tapKey(t, 'member-u1');
      await tapKey(t, 'member-role-viewer');
      await tapKey(t, 'member-save');
      expect(fake.saved.single.uid, 'u1');
      expect(fake.saved.single.role, InviteRole.viewer);
      expect(find.text('Access updated'), findsOneWidget);
      expect(
        t.widget<Text>(f('member-summary-u1')).data,
        'See health data (vitals, symptoms, doctors)',
      );
    });

    testWidgets(
      'a viewer promoted to caregiver gets only what is switched on',
      (t) async {
        final fake = FakePermissions();
        await open(t, fake);
        await tapKey(t, 'member-u2');
        await tapKey(t, 'member-role-caregiver');
        await tapKey(t, 'member-perm-log');
        await tapKey(t, 'member-save');
        final m = fake.saved.single;
        expect(m.role, InviteRole.caregiver);
        expect(m.logDoses, isTrue);
        expect(m.editMedications, isFalse);
        expect(m.health, isFalse);
      },
    );

    testWidgets('saving without a change just closes', (t) async {
      final fake = FakePermissions();
      await open(t, fake);
      await tapKey(t, 'member-u1');
      await tapKey(t, 'member-save');
      expect(fake.saved, isEmpty);
      expect(find.text('Access updated'), findsNothing);
    });

    testWidgets('a failed save stays open with a plain message', (t) async {
      final fake = FakePermissions()..saveError = StateError('boom');
      await open(t, fake);
      await tapKey(t, 'member-u1');
      await tapKey(t, 'member-perm-health');
      await tapKey(t, 'member-save');
      expect(f('member-error'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(f('member-save'), findsOneWidget);
    });
  });

  group('Removing', () {
    testWidgets('asks first, then removes and says so', (t) async {
      final fake = FakePermissions();
      await open(t, fake);
      await tapKey(t, 'member-u1');
      await tapKey(t, 'member-remove');
      expect(find.text('Remove Bilal?'), findsOneWidget);
      await t.tap(f('member-remove-cancel'));
      await t.pumpAndSettle();
      expect(fake.removed, isEmpty);
      await tapKey(t, 'member-remove');
      await t.tap(f('member-remove-confirm'));
      await t.pumpAndSettle();
      expect(fake.removed, ['u1']);
      expect(find.text('Bilal no longer has access'), findsOneWidget);
      expect(find.text('Bilal'), findsNothing);
    });

    testWidgets('a failed removal keeps the person and says so', (t) async {
      final fake = FakePermissions()..removeError = StateError('x');
      await open(t, fake);
      await tapKey(t, 'member-u1');
      await tapKey(t, 'member-remove');
      await t.tap(f('member-remove-confirm'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not remove access'), findsOneWidget);
      expect(fake.removed, isEmpty);
    });
  });

  testWidgets('cards say what they are and are big enough', (t) async {
    await open(t, FakePermissions());
    final h = t.ensureSemantics();
    expect(t.getSize(f('member-u1')).height, greaterThanOrEqualTo(64));
    expect(find.byTooltip('Back'), findsOneWidget);
    await tapKey(t, 'member-u1');
    expect(
      t
          .getSemantics(f('member-role-caregiver'))
          .flagsCollection
          .isSelected
          .toString(),
      contains('isTrue'),
    );
    expect(t.getSize(f('member-save')).height, greaterThanOrEqualTo(48));
    h.dispose();
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          final fake = FakePermissions(
            members: [
              bilal.copyWith(),
              MemberAccess(
                uid: 'u3',
                name: 'A rather long member name that keeps going on and on',
                role: InviteRole.caregiver,
                editMedications: true,
                logDoses: true,
                health: true,
                joinedAt: DateTime(2026, 11, 2),
              ),
            ],
          );
          await open(t, fake, locale: Locale(code), screen: Size(w, 2400));
          expect(t.takeException(), isNull);
          await tapKey(t, 'member-u3');
          expect(t.takeException(), isNull);
          await tapKey(t, 'member-remove');
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, FakePermissions(), screen: const Size(320, 4200));
      await tapKey(t, 'member-u1');
      expect(t.takeException(), isNull);
    });
  });
}
