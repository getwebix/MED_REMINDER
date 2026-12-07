import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/repositories/pharmacy_repository.dart';

void main() {
  Pharmacy pharmacy(String id, {bool primary = false}) => Pharmacy(
    id: id,
    memberId: 'm',
    name: id,
    phone: '',
    isPrimary: primary,
    linkedMedicationIds: const [],
  );

  test('choosing a primary pharmacy clears only the old primary ones', () {
    final existing = [
      pharmacy('a', primary: true),
      pharmacy('b'),
      pharmacy('c'),
    ];

    expect(PharmacyRepository.primaryChanges(existing, 'b'), {
      'a': false,
      'b': true,
    });
    expect(PharmacyRepository.primaryChanges(existing, 'a'), {'a': true});
    expect(PharmacyRepository.primaryChanges(const [], 'new'), {'new': true});
  });
}
