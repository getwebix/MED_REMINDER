import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/email_format.dart';
import 'package:med_remind_app/core/password_policy.dart';

void main() {
  group('PasswordPolicy.isAcceptable', () {
    test('8 to 64 characters are accepted', () {
      expect(PasswordPolicy.isAcceptable('a' * 8), isTrue);
      expect(PasswordPolicy.isAcceptable('a' * 64), isTrue);
      expect(PasswordPolicy.isAcceptable('correct horse battery'), isTrue);
    });

    test('too short or too long is refused', () {
      expect(PasswordPolicy.isAcceptable(''), isFalse);
      expect(PasswordPolicy.isAcceptable('a' * 7), isFalse);
      expect(PasswordPolicy.isAcceptable('a' * 65), isFalse);
    });

    test('no symbol or digit is forced', () {
      expect(PasswordPolicy.isAcceptable('onlyletters'), isTrue);
    });
  });

  group('PasswordPolicy.strength', () {
    test('empty is none', () {
      expect(PasswordPolicy.strength(''), PasswordStrength.none);
    });

    test('shorter than 8 is always weak, however mixed', () {
      expect(PasswordPolicy.strength('a'), PasswordStrength.weak);
      expect(PasswordPolicy.strength('Ab1!'), PasswordStrength.weak);
      expect(PasswordPolicy.strength('Ab1!xyz'), PasswordStrength.weak);
    });

    test('8 plain lowercase letters are weak', () {
      expect(PasswordPolicy.strength('abcdefgh'), PasswordStrength.weak);
    });

    test('adding capitals / digits / symbols raises it', () {
      expect(PasswordPolicy.strength('Abcdefgh'), PasswordStrength.weak);
      expect(PasswordPolicy.strength('Abcdefg1'), PasswordStrength.good);
      expect(PasswordPolicy.strength('Abcdef1!'), PasswordStrength.good);
      expect(PasswordPolicy.strength('Abcdef1!xyz9'), PasswordStrength.strong);
    });

    test('a long passphrase is at least good', () {
      expect(
        PasswordPolicy.strength('correcthorsebattery'),
        isIn([PasswordStrength.good, PasswordStrength.strong]),
      );
    });

    test('long and mixed is strong', () {
      expect(
        PasswordPolicy.strength('Correct-Horse-9-Battery'),
        PasswordStrength.strong,
      );
    });

    test('spaces do not count as a symbol', () {
      expect(
        PasswordPolicy.strength('abc defg'),
        PasswordPolicy.strength('abcdefgh'),
      );
    });
  });

  group('isValidEmailFormat', () {
    test('accepts normal addresses and trims spaces', () {
      expect(isValidEmailFormat('a@b.co'), isTrue);
      expect(isValidEmailFormat('  first.last@mail.example.com '), isTrue);
      expect(isValidEmailFormat('first-last_1@x-y.org'), isTrue);
    });

    test('rejects broken ones', () {
      for (final bad in [
        '',
        '  ',
        'abc',
        'a@b',
        '@b.com',
        'a@.com',
        'a b@c.com',
        'a@b c.com',
      ]) {
        expect(isValidEmailFormat(bad), isFalse, reason: bad);
      }
    });
  });
}
