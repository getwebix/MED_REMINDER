import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

void main() {
  group('medicineTypeFromForm', () {
    test('reads the stored forms, ignoring case and spaces', () {
      expect(medicineTypeFromForm('Capsule'), MedicineType.capsule);
      expect(medicineTypeFromForm('  liquid '), MedicineType.liquid);
      expect(medicineTypeFromForm('DROPS'), MedicineType.drops);
      expect(medicineTypeFromForm('injection'), MedicineType.injection);
      expect(medicineTypeFromForm('Tablet'), MedicineType.tablet);
    });

    test('unknown, empty or missing is a tablet', () {
      expect(medicineTypeFromForm(null), MedicineType.tablet);
      expect(medicineTypeFromForm(''), MedicineType.tablet);
      expect(medicineTypeFromForm('Extended Release'), MedicineType.tablet);
    });
  });

  test('every type has an icon', () {
    for (final t in MedicineType.values) {
      expect(t.icon, isA<IconData>());
    }
  });

  group('labels follow the language', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      test(code, () async {
        final l10n = await AppLocalizations.delegate.load(Locale(code));
        final labels = MedicineType.values.map((t) => t.label(l10n)).toList();
        expect(labels.every((l) => l.trim().isNotEmpty), isTrue);
        // Every type reads differently from the others.
        expect(labels.toSet().length, MedicineType.values.length);
        if (code != 'en') {
          final en = await AppLocalizations.delegate.load(const Locale('en'));
          final english = MedicineType.values.map((t) => t.label(en)).toList();
          expect(labels, isNot(english), reason: 'translated, not English');
        }
      });
    }
  });
}
