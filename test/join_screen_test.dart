import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/invites/family_invite.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/features/profile/join_screen.dart';
import 'package:med_remind_app/features/profile/join_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeJoin implements JoinSource {
  FakeJoin({this.invite, this.uid = 'me'});
  FamilyInvite? invite;
  @override
  String? uid;
  Object? lookupError;
  Object? acceptError;
  bool already = false;
  final looked = <String>[];
  final accepted = <String>[];

  @override
  String? get currentUid => uid;

  @override
  Future<FamilyInvite?> lookup(String code) async {
    looked.add(code);
    if (lookupError != null) throw lookupError!;
    return invite;
  }

  @override
  Future<bool> alreadyHasAccess(String profileId) async => already;

  @override
  Future<void> accept(FamilyInvite i) async {
    if (acceptError != null) throw acceptError!;
    accepted.add(i.code);
  }
}

int opened = 0;

/// 5 Dec 2026, 12:00.
DateTime clock() => DateTime(2026, 12, 5, 12);

FamilyInvite make({
  InviteRole role = InviteRole.viewer,
  bool edit = false,
  bool log = false,
  bool health = false,
  InviteStatus status = InviteStatus.pending,
  DateTime? expires,
  String inviterName = 'Hammad',
  String inviterUid = 'owner',
  String? acceptedBy,
}) => FamilyInvite(
  code: 'ABCDEFGHJKMN',
  profileId: 'p1',
  profileName: 'Amina',
  inviterName: inviterName,
  role: role,
  editMedications: edit,
  logDoses: log,
  health: health,
  status: status,
  createdAt: DateTime(2026, 12, 1),
  expiresAt: expires ?? DateTime(2026, 12, 8),
  inviterUid: inviterUid,
  acceptedBy: acceptedBy,
);

Future<void> open(
  WidgetTester t,
  FakeJoin fake, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1800),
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
                  builder: (_) => JoinScreen(
                    key: UniqueKey(),
                    source: fake,
                    clock: clock,
                    openApp: () => opened++,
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

Future<void> look(WidgetTester t, String text) async {
  await t.enterText(f('join-code'), text);
  await t.tap(f('join-lookup'));
  await t.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = 0;
  });

  group('Looking up a code', () {
    testWidgets('a wrong shape is refused without asking the server', (
      t,
    ) async {
      final fake = FakeJoin(invite: make());
      await open(t, fake);
      await look(t, 'ABC');
      expect(find.textContaining('not a valid code'), findsOneWidget);
      expect(fake.looked, isEmpty);
    });

    testWidgets('capitals, spaces and dashes do not matter', (t) async {
      final fake = FakeJoin(invite: make());
      await open(t, fake);
      await look(t, ' abcd-efgh jkmn ');
      expect(fake.looked, ['ABCDEFGHJKMN']);
      expect(f('join-offer'), findsOneWidget);
    });

    testWidgets('no such invite says so', (t) async {
      await open(t, FakeJoin());
      await look(t, 'ABCDEFGHJKMN');
      expect(find.textContaining('No invite was found'), findsOneWidget);
      expect(f('join-offer'), findsNothing);
    });

    testWidgets('a lookup that fails says so plainly', (t) async {
      final fake = FakeJoin()..lookupError = StateError('boom');
      await open(t, fake);
      await look(t, 'ABCDEFGHJKMN');
      expect(find.textContaining('Could not check the code'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
    });

    for (final c in <(String, FamilyInvite, String)>[
      (
        'used',
        make(status: InviteStatus.accepted, acceptedBy: 'x'),
        'already been used',
      ),
      ('revoked', make(status: InviteStatus.revoked), 'cancelled this invite'),
      ('expired', make(expires: DateTime(2026, 12, 5, 11)), 'has expired'),
      ('own', make(inviterUid: 'me'), 'your own invite'),
      (
        'joined by me',
        make(status: InviteStatus.accepted, acceptedBy: 'me'),
        'already have access',
      ),
    ]) {
      testWidgets('${c.$1}: says why and offers nothing', (t) async {
        await open(t, FakeJoin(invite: c.$2));
        await look(t, 'ABCDEFGHJKMN');
        expect(find.textContaining(c.$3), findsOneWidget);
        expect(f('join-offer'), findsNothing);
      });
    }

    testWidgets('a profile the person is already on is recognised', (t) async {
      final fake = FakeJoin(invite: make())..already = true;
      await open(t, fake);
      await look(t, 'ABCDEFGHJKMN');
      expect(find.textContaining('already have access'), findsOneWidget);
      expect(f('join-offer'), findsNothing);
    });

    testWidgets('changing the code hides the offer', (t) async {
      await open(t, FakeJoin(invite: make()));
      await look(t, 'ABCDEFGHJKMN');
      expect(f('join-offer'), findsOneWidget);
      await t.enterText(f('join-code'), 'ABCDEFGHJKM');
      await t.pump();
      expect(f('join-offer'), findsNothing);
    });
  });

  group('The offer', () {
    testWidgets('a viewer is told exactly that nothing can be changed', (
      t,
    ) async {
      await open(t, FakeJoin(invite: make()));
      await look(t, 'ABCDEFGHJKMN');
      expect(
        find.text("Hammad invited you to Amina's profile"),
        findsOneWidget,
      );
      expect(find.text('Viewer'), findsOneWidget);
      expect(
        find.textContaining('not be able to change anything'),
        findsOneWidget,
      );
      expect(find.text('Add and change medicines'), findsNothing);
      expect(find.text('Valid until Dec 8, 2026'), findsOneWidget);
    });

    testWidgets('a caregiver sees only what was granted', (t) async {
      await open(
        t,
        FakeJoin(
          invite: make(role: InviteRole.caregiver, log: true, health: true),
        ),
      );
      await look(t, 'ABCDEFGHJKMN');
      expect(find.text('Caregiver'), findsOneWidget);
      expect(find.text('Record doses taken or skipped'), findsOneWidget);
      expect(
        find.text('See health data (vitals, symptoms, doctors)'),
        findsOneWidget,
      );
      expect(find.text('Add and change medicines'), findsNothing);
      expect(
        find.textContaining('not be able to change anything'),
        findsNothing,
      );
    });

    testWidgets('an invite without the inviter name still reads well', (
      t,
    ) async {
      await open(t, FakeJoin(invite: make(inviterName: '')));
      await look(t, 'ABCDEFGHJKMN');
      expect(find.text("You were invited to Amina's profile"), findsOneWidget);
    });
  });

  group('Accepting', () {
    testWidgets('joins, says so, and Open selects that profile', (t) async {
      final fake = FakeJoin(invite: make());
      await open(t, fake);
      await look(t, 'ABCDEFGHJKMN');
      await t.tap(f('join-accept'));
      await t.pumpAndSettle();
      expect(fake.accepted, ['ABCDEFGHJKMN']);
      expect(find.text("You joined Amina's profile"), findsOneWidget);
      await t.tap(f('join-open'));
      await t.pumpAndSettle();
      expect(ProfileController.instance.memberId, 'p1');
      expect(ProfileController.instance.displayName, 'Amina');
      expect(opened, 1);
    });

    testWidgets(
      'a refused accept says why it may be and asks to look up again',
      (t) async {
        final fake = FakeJoin(invite: make())..acceptError = StateError('boom');
        await open(t, fake);
        await look(t, 'ABCDEFGHJKMN');
        await t.tap(f('join-accept'));
        await t.pumpAndSettle();
        expect(find.textContaining('Could not join'), findsOneWidget);
        expect(find.textContaining('boom'), findsNothing);
        expect(f('join-done'), findsNothing);
        expect(f('join-offer'), findsNothing);
      },
    );

    testWidgets('Done just closes the screen', (t) async {
      await open(t, FakeJoin(invite: make()));
      await look(t, 'ABCDEFGHJKMN');
      await t.tap(f('join-accept'));
      await t.pumpAndSettle();
      await t.tap(f('join-finish'));
      await t.pumpAndSettle();
      expect(find.byType(JoinScreen), findsNothing);
    });
  });

  testWidgets('buttons are real and big enough', (t) async {
    await open(t, FakeJoin(invite: make()));
    await look(t, 'ABCDEFGHJKMN');
    final h = t.ensureSemantics();
    expect(t.getSize(f('join-lookup')).height, greaterThanOrEqualTo(48));
    expect(t.getSize(f('join-accept')).height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Back'), findsOneWidget);
    h.dispose();
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final w in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $w fits', (t) async {
          await open(
            t,
            FakeJoin(
              invite: make(
                role: InviteRole.caregiver,
                edit: true,
                log: true,
                health: true,
                inviterName: 'A rather long inviter name that keeps going',
              ),
            ),
            locale: Locale(code),
            screen: Size(w, 2200),
          );
          await look(t, 'ABCDEFGHJKMN');
          expect(t.takeException(), isNull);
          await t.tap(f('join-accept'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        FakeJoin(
          invite: make(role: InviteRole.caregiver, edit: true, log: true),
        ),
        screen: const Size(320, 3600),
      );
      await look(t, 'ABCDEFGHJKMN');
      expect(t.takeException(), isNull);
    });
  });
}
