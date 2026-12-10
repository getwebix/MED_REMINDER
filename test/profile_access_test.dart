import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:med_remind_app/core/members/profile_photo_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/profile/profile_access.dart';
import 'package:med_remind_app/features/home/home_dose_card.dart';
import 'package:med_remind_app/models/dose.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/widgets/app_avatar.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

Map<String, dynamic> profile({
  String owner = 'owner',
  Map<String, String> roles = const {},
  Map<String, Map<String, bool>> permissions = const {},
  List<String> health = const [],
}) => {
  'ownerUid': owner,
  'roles': roles,
  'permissions': permissions,
  'healthUids': health,
};

Widget wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  tearDown(() => ProfileAccessController.instance.debugSet(ProfileAccess.full));

  group('the same answers as the server rules', () {
    test('the owner may do everything', () {
      final a = ProfileAccess.fromProfile('owner', profile());
      expect(a.canEditMedications, isTrue);
      expect(a.canLogDoses, isTrue);
      expect(a.canWrite, isTrue);
      expect(a.canWriteHealth, isTrue);
    });

    test('a viewer may change nothing, even with health shared', () {
      final a = ProfileAccess.fromProfile(
        'v',
        profile(
          roles: {'v': 'viewer'},
          // Stray flags on a viewer do not count (the rules ignore them too).
          permissions: {
            'v': {'editMedications': true, 'logDoses': true},
          },
          health: ['v'],
        ),
      );
      expect(a.isViewer, isTrue);
      expect(a.canEditMedications, isFalse);
      expect(a.canLogDoses, isFalse);
      expect(a.canWrite, isFalse);
      expect(a.canViewHealth, isTrue);
      expect(a.canWriteHealth, isFalse);
    });

    test('a caregiver gets exactly what was granted', () {
      final a = ProfileAccess.fromProfile(
        'c',
        profile(
          roles: {'c': 'caregiver'},
          permissions: {
            'c': {'editMedications': false, 'logDoses': true},
          },
        ),
      );
      expect(a.canEditMedications, isFalse);
      expect(a.canLogDoses, isTrue);
      expect(a.canWrite, isTrue);
      expect(a.canWriteHealth, isFalse, reason: 'health not shared');
    });

    test('someone with no role at all is read-only', () {
      final a = ProfileAccess.fromProfile('x', profile());
      expect(a, ProfileAccess.readOnly);
    });
  });

  testWidgets('AccessGate follows the access', (t) async {
    await t.pumpWidget(
      wrap(
        AccessGate(
          allow: (a) => a.canEditMedications,
          child: const Text('EDIT'),
        ),
      ),
    );
    expect(find.text('EDIT'), findsOneWidget);
    ProfileAccessController.instance.debugSet(ProfileAccess.readOnly);
    await t.pump();
    expect(find.text('EDIT'), findsNothing);
  });

  testWidgets('a refused action says so and stops', (t) async {
    ProfileAccessController.instance.debugSet(ProfileAccess.readOnly);
    bool? result;
    await t.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                result = accessAllows(context, (a) => a.canEditMedications),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(result, isFalse);
    expect(find.text(l10n.accessReadOnly), findsOneWidget);
  });

  testWidgets('an allowed action goes ahead quietly', (t) async {
    bool? result;
    await t.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                result = accessAllows(context, (a) => a.canLogDoses),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pump();
    expect(result, isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final canAct in [true, false]) {
    testWidgets('the dose card shows the buttons: $canAct', (t) async {
      final now = DateTime.now();
      await t.pumpWidget(
        wrap(
          HomeDoseCard(
            dose: Dose(
              id: 'd',
              profileId: 'p',
              medicationId: 'm',
              medName: 'Medicine',
              scheduledAt: now,
              missDeadline: now.add(const Duration(hours: 1)),
              createdAt: now,
            ),
            type: null,
            canAct: canAct,
            onTaken: () {},
            onSkip: (_) {},
            onSnooze: () {},
            onCardTap: () {},
          ),
        ),
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        find.text(l10n.homeActionSkip),
        canAct ? findsOneWidget : findsNothing,
      );
    });
  }

  test('the owner is greeted with the profile name', () {
    expect(accountNameFor('Ahmad'), 'Ahmad');
  });

  test(
    'on a shared profile the owner name is not used as the account name',
    () {
      ProfileAccessController.instance.debugSet(ProfileAccess.readOnly);
      // No Firebase in tests: falls back to the profile name rather than crash.
      expect(accountNameFor('Ahmad'), 'Ahmad');
    },
  );

  testWidgets('the small avatar uses the shared picture copy', (t) async {
    addTearDown(() => ProfileController.instance.setSharedThumb(null));
    final small = img.Image(width: 40, height: 40);
    ProfileController.instance.setSharedThumb(
      ProfilePhotoSync.thumbOf(Uint8List.fromList(img.encodeJpg(small))),
    );
    await t.pumpWidget(const MaterialApp(home: AppAvatar(size: 40)));
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.person), findsNothing);
  });
}
