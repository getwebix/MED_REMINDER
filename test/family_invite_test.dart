import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/invites/family_invite.dart';

void main() {
  group('InviteCode', () {
    test('generates 12 characters of the allowed alphabet', () {
      final rng = Random(1);
      for (var i = 0; i < 200; i++) {
        final c = InviteCode.generate(rng);
        expect(c.length, 12);
        expect(RegExp(r'^[2-9A-HJ-NP-Z]{12}$').hasMatch(c), isTrue, reason: c);
      }
    });

    test('the alphabet matches the server rule exactly', () {
      final rule = RegExp(r'^[2-9A-HJ-NP-Z]$');
      for (final unit in InviteCode.alphabet.codeUnits) {
        expect(rule.hasMatch(String.fromCharCode(unit)), isTrue);
      }
      // Every character the rule allows is in the alphabet.
      var count = 0;
      for (var u = 32; u < 127; u++) {
        if (rule.hasMatch(String.fromCharCode(u))) count++;
      }
      expect(count, InviteCode.alphabet.length);
    });

    test('two codes differ', () {
      expect(InviteCode.generate(), isNot(InviteCode.generate()));
    });

    test('format puts a dash every 4 characters', () {
      expect(InviteCode.format('ABCDEFGHJKMN'), 'ABCD-EFGH-JKMN');
    });

    test('parse ignores case, spaces, dashes', () {
      expect(InviteCode.parse(' abcd-efgh jkmn '), 'ABCDEFGHJKMN');
      expect(InviteCode.parse('ABCD EFGH JKMN'), 'ABCDEFGHJKMN');
    });

    test('parse refuses wrong length and forbidden characters', () {
      expect(InviteCode.parse(''), isNull);
      expect(InviteCode.parse(null), isNull);
      expect(InviteCode.parse('ABCDEFGHJKM'), isNull);
      expect(InviteCode.parse('ABCDEFGHJKMNP'), isNull);
      expect(InviteCode.parse('ABCDEFGHJKM0'), isNull);
      expect(InviteCode.parse('ABCDEFGHJKMO'), isNull);
      expect(InviteCode.parse('ABCDEFGHJKMI'), isNull);
    });
  });

  group('InviteOffer', () {
    test('a viewer is read-only whatever the flags say', () {
      final o = const InviteOffer(
        role: InviteRole.viewer,
        editMedications: true,
        logDoses: true,
        health: true,
      ).normalized();
      expect(o.editMedications, isFalse);
      expect(o.logDoses, isFalse);
      expect(o.health, isTrue);
    });

    test('a caregiver keeps what was chosen', () {
      final o = const InviteOffer(
        role: InviteRole.caregiver,
        logDoses: true,
      ).normalized();
      expect(o.logDoses, isTrue);
      expect(o.editMedications, isFalse);
    });
  });

  group('FamilyInvite', () {
    DateTime? toDate(Object? v) => v is DateTime ? v : null;
    final now = DateTime(2026, 12, 5, 12);

    FamilyInvite make(Map<String, dynamic> over) => FamilyInvite.fromMap(
      'ABCDEFGHJKMN',
      {
        'profileId': 'p1',
        'profileName': 'Amina',
        'inviterName': 'Hammad',
        'role': 'caregiver',
        'editMedications': true,
        'logDoses': true,
        'health': false,
        'status': 'pending',
        'createdAt': DateTime(2026, 12, 1),
        'expiresAt': DateTime(2026, 12, 8),
        ...over,
      },
      toDate: toDate,
    );

    test('reads the stored fields', () {
      final i = make({});
      expect(i.role, InviteRole.caregiver);
      expect(i.editMedications, isTrue);
      expect(i.profileName, 'Amina');
      expect(i.isOpen(now), isTrue);
    });

    test('expired, accepted and revoked invites are not open', () {
      expect(make({'expiresAt': DateTime(2026, 12, 5, 12)}).isOpen(now), isFalse);
      expect(make({'status': 'accepted'}).isOpen(now), isFalse);
      expect(make({'status': 'revoked'}).isOpen(now), isFalse);
    });

    test('damaged data falls back to the safest reading', () {
      final i = make({'role': 'weird', 'status': 'weird', 'logDoses': 'yes'});
      expect(i.role, InviteRole.viewer);
      expect(i.logDoses, isFalse);
      expect(i.status, InviteStatus.pending);
    });
  });
}
