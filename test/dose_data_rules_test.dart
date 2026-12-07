import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';
import 'package:med_remind_app/repositories/dose_repository.dart';
import 'package:med_remind_app/repositories/medication_repository.dart';

void main() {
  test('stock changes only when it can be counted', () {
    expect(DoseRepository.stockDelta(quantityOnHand: 30, doseAmount: 2), -2);
    // Only what is left is taken; the count never goes below zero.
    expect(DoseRepository.stockDelta(quantityOnHand: 1, doseAmount: 2), -1);
    expect(DoseRepository.stockDelta(quantityOnHand: 0, doseAmount: 1), isNull);
    // No stock entered: nothing to count down from.
    expect(DoseRepository.stockDelta(doseAmount: 1), isNull);
    expect(DoseRepository.stockDelta(quantityOnHand: 30), isNull);
    // Half a tablet is not rounded to a number that is not true.
    expect(
      DoseRepository.stockDelta(quantityOnHand: 30, doseAmount: 0.5),
      isNull,
    );
  });

  test('upcoming doses are remade when what they show changes', () {
    Medication med({String name = 'A', double amount = 1, double step = 5}) =>
        Medication.fromJson({
          'name': name,
          'doseAmount': amount,
          'schedule': Schedule.fromJson({
            'type': 'taper',
            'startDate': '2026-12-07',
            'taperSteps': [
              {
                'days': 3,
                'doseAmount': step,
                'times': ['08:00'],
              },
            ],
          }).toJson(),
        }, id: 'm1');

    expect(MedicationRepository.needsNewDoses(med(), med()), isFalse);
    expect(MedicationRepository.needsNewDoses(med(), med(name: 'B')), isTrue);
    expect(MedicationRepository.needsNewDoses(med(), med(amount: 2)), isTrue);
    expect(MedicationRepository.needsNewDoses(med(), med(step: 2.5)), isTrue);
  });
}
