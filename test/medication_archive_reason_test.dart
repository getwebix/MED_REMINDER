import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication.dart';

void main() {
  group('the archive reason when none is given', () {
    test(
      'is a code, not English words, and is not empty (the rules need text)',
      () {
        expect(Medication.discontinuedByUserCode, 'discontinued_by_user');
        expect(Medication.discontinuedByUserCode.isNotEmpty, isTrue);
        expect(Medication.discontinuedByUserCode.length <= 200, isTrue);
      },
    );

    test('the new code and the English text of older versions both count', () {
      expect(Medication.isDefaultArchiveReason('discontinued_by_user'), isTrue);
      expect(Medication.isDefaultArchiveReason('Discontinued by user'), isTrue);
      expect(Medication.isDefaultArchiveReason('Course completed'), isFalse);
      expect(Medication.isDefaultArchiveReason(''), isFalse);
    });

    test('has a text in every language', () async {
      for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
        final l10n = await AppLocalizations.delegate.load(Locale(code));
        expect(l10n.medsDiscontinuedByUser.trim(), isNotEmpty, reason: code);
      }
    });
  });
}
