import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/invites/family_invite.dart';
import 'package:med_remind_app/features/profile/invite_member_screen.dart';
import 'package:med_remind_app/features/profile/invite_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeInvites implements InviteSource {
  FakeInvites({this.owner = true, this.open = const []});
  bool owner;
  List<FamilyInvite> open;
  Object? infoError;
  Object? createError;
  Object? openError;
  Object? revokeError;
  Object? depError;
  final created = <({String profile, InviteOffer offer, String? rel})>[];
  final revoked = <String>[];
  final dependents = <({String name, String? rel})>[];
  int infoLoads = 0;

  @override
  Future<InviteProfileInfo?> profileInfo(String profileId) async {
    infoLoads++;
    if (infoError != null) throw infoError!;
    return InviteProfileInfo(name: 'Amina', isOwner: owner);
  }

  @override
  Future<FamilyInvite> createInvite({
    required String profileId,
    required String profileName,
    required InviteOffer offer,
    String? relationship,
  }) async {
    if (createError != null) throw createError!;
    created.add((
      profile: profileId,
      offer: offer.normalized(),
      rel: relationship,
    ));
    final i = invite('ABCDEFGHJKMN', offer.role);
    open = [i, ...open];
    return i;
  }

  @override
  Future<List<FamilyInvite>> openInvites(String profileId) async {
    if (openError != null) throw openError!;
    return open;
  }

  @override
  Future<void> revoke(String code) async {
    if (revokeError != null) throw revokeError!;
    revoked.add(code);
    open = open.where((i) => i.code != code).toList();
  }

  @override
  Future<String> createDependent({
    required String name,
    String? relationship,
  }) async {
    if (depError != null) throw depError!;
    dependents.add((name: name, rel: relationship));
    return 'dep1';
  }
}

FamilyInvite invite(String code, InviteRole role) => FamilyInvite(
  code: code,
  profileId: 'p1',
  profileName: 'Amina',
  inviterName: 'Hammad',
  role: role,
  editMedications: false,
  logDoses: false,
  health: false,
  status: InviteStatus.pending,
  createdAt: DateTime(2026, 12, 1),
  expiresAt: DateTime(2026, 12, 8),
);

InviteMemberResult? result;

Future<void> open(
  WidgetTester t,
  FakeInvites fake, {
  String? profileId = 'p1',
  List<String>? copied,
  List<String>? shared,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 2200),
}) async {
  result = null;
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
              onPressed: () async {
                result = await Navigator.of(context).push<InviteMemberResult>(
                  MaterialPageRoute(
                    builder: (_) => InviteMemberScreen(
                      key: UniqueKey(),
                      source: fake,
                      profileId: profileId,
                      copy: (text) async => copied?.add(text),
                      share: (text) async => shared?.add(text),
                    ),
                  ),
                );
              },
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
  group('Who can invite', () {
    testWidgets('no profile chosen: says so', (t) async {
      await open(t, FakeInvites(), profileId: null);
      expect(f('invite-no-profile'), findsOneWidget);
    });

    testWidgets('only the owner may invite: others see why, no button', (
      t,
    ) async {
      await open(t, FakeInvites(owner: false));
      expect(f('invite-not-owner'), findsOneWidget);
      expect(find.textContaining('Only the owner of Amina'), findsOneWidget);
      expect(f('invite-create'), findsNothing);
    });

    testWidgets('a profile that cannot be read says so and retries', (t) async {
      final fake = FakeInvites()..infoError = StateError('boom');
      await open(t, fake);
      expect(f('invite-info-failed'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      fake.infoError = null;
      await t.tap(f('invite-retry'));
      await t.pumpAndSettle();
      expect(f('invite-create'), findsOneWidget);
    });
  });

  group('Inviting an adult', () {
    testWidgets('creates a viewer invite and shows the code', (t) async {
      final fake = FakeInvites();
      await open(t, fake);
      expect(find.text('Sharing: Amina'), findsOneWidget);
      await tapKey(t, 'invite-create');
      expect(fake.created.single.offer.role, InviteRole.viewer);
      expect(f('invite-code'), findsOneWidget);
      expect(find.text('ABCD-EFGH-JKMN'), findsOneWidget);
      expect(find.textContaining('Valid for 7 days'), findsOneWidget);
    });

    testWidgets('a caregiver gets exactly the chosen permissions', (t) async {
      final fake = FakeInvites();
      await open(t, fake);
      await tapKey(t, 'invite-role-caregiver');
      await tapKey(t, 'invite-perm-log');
      await tapKey(t, 'invite-perm-health');
      await tapKey(t, 'invite-rel-Mother');
      await tapKey(t, 'invite-create');
      final o = fake.created.single.offer;
      expect(o.role, InviteRole.caregiver);
      expect(o.logDoses, isTrue);
      expect(o.editMedications, isFalse);
      expect(o.health, isTrue);
      expect(fake.created.single.rel, 'Mother');
    });

    testWidgets(
      'the write switches only show for a caregiver; a viewer sends none',
      (t) async {
        final fake = FakeInvites();
        await open(t, fake);
        expect(f('invite-perm-edit'), findsNothing);
        await tapKey(t, 'invite-role-caregiver');
        await tapKey(t, 'invite-perm-edit');
        await tapKey(t, 'invite-role-viewer');
        expect(f('invite-perm-edit'), findsNothing);
        await tapKey(t, 'invite-create');
        expect(fake.created.single.offer.editMedications, isFalse);
      },
    );

    testWidgets('the relationship is optional and can be cleared', (t) async {
      final fake = FakeInvites();
      await open(t, fake);
      await tapKey(t, 'invite-rel-Son');
      await tapKey(t, 'invite-rel-Son');
      await tapKey(t, 'invite-create');
      expect(fake.created.single.rel, isNull);
    });

    testWidgets('copy puts the code on the clipboard; share offers the text', (
      t,
    ) async {
      final copied = <String>[];
      final shared = <String>[];
      await open(t, FakeInvites(), copied: copied, shared: shared);
      await tapKey(t, 'invite-create');
      await tapKey(t, 'invite-copy');
      expect(copied, ['ABCD-EFGH-JKMN']);
      expect(find.text('Code copied'), findsOneWidget);
      await tapKey(t, 'invite-share');
      expect(shared.single, contains('ABCD-EFGH-JKMN'));
      expect(shared.single, contains('Amina'));
    });

    testWidgets('a failed create says so plainly and can be retried', (
      t,
    ) async {
      final fake = FakeInvites()..createError = StateError('boom');
      await open(t, fake);
      await tapKey(t, 'invite-create');
      expect(
        find.textContaining('Could not create the invite'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
      expect(f('invite-code'), findsNothing);
      fake.createError = null;
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await tapKey(t, 'invite-create');
      expect(f('invite-code'), findsOneWidget);
    });

    testWidgets('create another goes back to the choices', (t) async {
      await open(t, FakeInvites());
      await tapKey(t, 'invite-create');
      await tapKey(t, 'invite-another');
      expect(f('invite-create'), findsOneWidget);
    });
  });

  group('Open invites', () {
    testWidgets('are listed and can be revoked after asking', (t) async {
      final fake = FakeInvites(
        open: [invite('PQRSTUVWXYZ2', InviteRole.caregiver)],
      );
      await open(t, fake);
      expect(find.text('PQRS-TUVW-XYZ2'), findsOneWidget);
      expect(find.textContaining('Caregiver · until'), findsOneWidget);
      await tapKey(t, 'invite-revoke-PQRSTUVWXYZ2');
      await t.tap(f('invite-revoke-cancel'));
      await t.pumpAndSettle();
      expect(fake.revoked, isEmpty);
      await tapKey(t, 'invite-revoke-PQRSTUVWXYZ2');
      await t.tap(f('invite-revoke-confirm'));
      await t.pumpAndSettle();
      expect(fake.revoked, ['PQRSTUVWXYZ2']);
      expect(find.text('Invite revoked'), findsOneWidget);
      expect(find.text('PQRS-TUVW-XYZ2'), findsNothing);
    });

    testWidgets('a failed revoke says so; the invite stays', (t) async {
      final fake = FakeInvites(
        open: [invite('PQRSTUVWXYZ2', InviteRole.viewer)],
      )..revokeError = StateError('x');
      await open(t, fake);
      await tapKey(t, 'invite-revoke-PQRSTUVWXYZ2');
      await t.tap(f('invite-revoke-confirm'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not revoke'), findsOneWidget);
      expect(find.text('PQRS-TUVW-XYZ2'), findsOneWidget);
    });

    testWidgets('a list that cannot be read is said, not hidden', (t) async {
      final fake = FakeInvites()..openError = StateError('x');
      await open(t, fake);
      expect(f('invite-open-failed'), findsOneWidget);
    });
  });

  group('Dependent profile', () {
    testWidgets('an empty name shows an error under the field', (t) async {
      final fake = FakeInvites();
      await open(t, fake);
      await tapKey(t, 'invite-type-dependent');
      await tapKey(t, 'invite-dep-create');
      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(fake.dependents, isEmpty);
    });

    testWidgets('creates the profile, says so and closes', (t) async {
      final fake = FakeInvites();
      await open(t, fake);
      await tapKey(t, 'invite-type-dependent');
      await t.enterText(f('invite-dep-name'), '  Sara   Khan ');
      await tapKey(t, 'invite-rel-Daughter');
      await tapKey(t, 'invite-dep-create');
      expect(fake.dependents.single.name, 'Sara Khan');
      expect(fake.dependents.single.rel, 'Daughter');
      expect(result, InviteMemberResult.dependentCreated);
      expect(find.text("Sara Khan's profile was created"), findsOneWidget);
    });

    testWidgets('a failed create stays open with a plain message', (t) async {
      final fake = FakeInvites()..depError = StateError('boom');
      await open(t, fake);
      await tapKey(t, 'invite-type-dependent');
      await t.enterText(f('invite-dep-name'), 'Sara');
      await tapKey(t, 'invite-dep-create');
      expect(
        find.textContaining('Could not create the profile'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
      expect(result, isNull);
    });

    testWidgets('a non-owner can still create a dependent profile', (t) async {
      await open(t, FakeInvites(owner: false));
      await tapKey(t, 'invite-type-dependent');
      expect(f('invite-dep-create'), findsOneWidget);
    });
  });

  testWidgets('the cards and chips say they are selected and are big enough', (
    t,
  ) async {
    await open(t, FakeInvites());
    final h = t.ensureSemantics();
    expect(
      t
          .getSemantics(f('invite-type-adult'))
          .flagsCollection
          .isSelected
          .toString(),
      contains('isTrue'),
    );
    expect(t.getSize(f('invite-rel-Son')).height, greaterThanOrEqualTo(44));
    expect(t.getSize(f('invite-create')).height, greaterThanOrEqualTo(48));
    h.dispose();
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          final fake = FakeInvites(
            open: [invite('PQRSTUVWXYZ2', InviteRole.caregiver)],
          );
          await open(t, fake, locale: Locale(code), screen: Size(w, 2800));
          await tapKey(t, 'invite-role-caregiver');
          await tapKey(t, 'invite-create');
          expect(t.takeException(), isNull);
          await tapKey(t, 'invite-another');
          await tapKey(t, 'invite-type-dependent');
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        FakeInvites(open: [invite('PQRSTUVWXYZ2', InviteRole.viewer)]),
        screen: const Size(320, 4200),
      );
      await tapKey(t, 'invite-create');
      expect(t.takeException(), isNull);
    });
  });
}
