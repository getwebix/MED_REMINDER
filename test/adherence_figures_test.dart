import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/calendar/adherence_data.dart';
import 'package:med_remind_app/features/calendar/adherence_figures.dart';
import 'package:med_remind_app/models/dose.dart';

final now = DateTime.utc(2026, 11, 20, 12);

Dose dose(
  String id,
  DoseStatus status, {
  String med = 'm1',
  String name = 'Metformin',
  DateTime? deadline,
  bool prn = false,
  String label = '1 tablet',
}) {
  final at = DateTime.utc(2026, 11, 18, 4);
  return Dose(
    // A dose is as-needed when its id says so.
    id: prn ? '${id}_prn_x' : id,
    profileId: 'p',
    medicationId: med,
    medName: name,
    doseLabel: label,
    scheduledAt: at,
    missDeadline: deadline ?? at.add(const Duration(minutes: 30)),
    status: status,
    createdAt: at,
  );
}

void main() {
  group('the percentage', () {
    test('no doses: zero, nothing to compare', () {
      final f = AdherenceFigures.build(doses: const [], now: now);
      expect(f.total.percent, 0);
      expect(f.total.decided, 0);
      expect(f.change, isNull);
      expect(f.medications, isEmpty);
    });

    test('taken / (taken + missed + skipped)', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken),
          dose('b', DoseStatus.taken),
          dose('c', DoseStatus.missed),
          dose('d', DoseStatus.skipped),
        ],
        now: now,
      );
      expect(f.total.percent, 50);
      expect(f.total.taken, 2);
      expect(f.total.missed, 1);
      expect(f.total.skipped, 1);
    });

    test('2 taken and 1 missed is 67 (rounded)', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken),
          dose('b', DoseStatus.taken),
          dose('c', DoseStatus.missed),
        ],
        now: now,
      );
      expect(f.total.percent, 67);
    });

    test('a dose still waiting is not part of it', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken),
          dose(
            'b',
            DoseStatus.pending,
            deadline: now.add(const Duration(hours: 1)),
          ),
          dose('c', DoseStatus.snoozed),
        ],
        now: now,
      );
      expect(f.total.percent, 100);
      expect(f.total.decided, 1);
    });

    test('a pending dose past its deadline is missed', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken),
          dose(
            'b',
            DoseStatus.pending,
            deadline: now.subtract(const Duration(hours: 1)),
          ),
        ],
        now: now,
      );
      expect(f.total.missed, 1);
      expect(f.total.percent, 50);
    });

    test('as-needed doses never count', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken, prn: true),
          dose('b', DoseStatus.taken, prn: true),
          dose('c', DoseStatus.missed),
        ],
        now: now,
      );
      expect(f.total.taken, 0);
      expect(f.total.percent, 0);
      expect(f.medications.single.counts.decided, 1);
    });
  });

  group('per medicine', () {
    test('medicines are told apart by id, not by name', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken, med: 'x', name: 'Aspirin'),
          dose('b', DoseStatus.missed, med: 'y', name: 'Aspirin'),
        ],
        now: now,
      );
      expect(f.medications, hasLength(2));
    });

    test('best adherence first, then more doses, then name', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.missed, med: 'low', name: 'Low'),
          dose('b', DoseStatus.taken, med: 'high', name: 'High'),
          dose('c', DoseStatus.taken, med: 'high2', name: 'Alpha'),
          dose('d', DoseStatus.taken, med: 'high2', name: 'Alpha'),
        ],
        now: now,
      );
      expect(f.medications.map((m) => m.name), ['Alpha', 'High', 'Low']);
    });

    test('the dose label is kept', () {
      final f = AdherenceFigures.build(
        doses: [dose('a', DoseStatus.taken, label: '2 tablets')],
        now: now,
      );
      expect(f.medications.single.doseLabel, '2 tablets');
    });

    test('choosing a medicine narrows the total, not the list', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken, med: 'x'),
          dose('b', DoseStatus.missed, med: 'y'),
        ],
        now: now,
        medicationId: 'x',
      );
      expect(f.total.percent, 100);
      expect(f.medications, hasLength(2));
    });
  });

  group('comparison with the period before', () {
    test('better: a positive change', () {
      final f = AdherenceFigures.build(
        doses: [dose('a', DoseStatus.taken), dose('b', DoseStatus.taken)],
        previous: [dose('p', DoseStatus.taken), dose('q', DoseStatus.missed)],
        now: now,
      );
      expect(f.previousPercent, 50);
      expect(f.change, 50);
    });

    test('worse: a negative change', () {
      final f = AdherenceFigures.build(
        doses: [dose('a', DoseStatus.taken), dose('b', DoseStatus.missed)],
        previous: [dose('p', DoseStatus.taken)],
        now: now,
      );
      expect(f.change, -50);
    });

    test('no doses with an outcome before: nothing to compare', () {
      final f = AdherenceFigures.build(
        doses: [dose('a', DoseStatus.taken)],
        previous: const [],
        now: now,
      );
      expect(f.previousPercent, isNull);
      expect(f.change, isNull);
    });

    test('the period before could not be read: nothing to compare', () {
      final f = AdherenceFigures.build(
        doses: [dose('a', DoseStatus.taken)],
        now: now,
      );
      expect(f.change, isNull);
    });

    test('nothing to compare when this period has no outcomes', () {
      final f = AdherenceFigures.build(
        doses: const [],
        previous: [dose('p', DoseStatus.taken)],
        now: now,
      );
      expect(f.change, isNull);
    });

    test('the chosen medicine is compared with itself', () {
      final f = AdherenceFigures.build(
        doses: [
          dose('a', DoseStatus.taken, med: 'x'),
          dose('b', DoseStatus.missed, med: 'y'),
        ],
        previous: [
          dose('p', DoseStatus.missed, med: 'x'),
          dose('q', DoseStatus.taken, med: 'y'),
        ],
        now: now,
        medicationId: 'x',
      );
      expect(f.total.percent, 100);
      expect(f.previousPercent, 0);
      expect(f.change, 100);
    });
  });

  group('previousPeriod', () {
    test('7 days ending 20 Nov: the 7 days before', () {
      final r = AdherenceData.previousPeriod(
        DateTime(2026, 11, 14),
        DateTime(2026, 11, 20),
      );
      expect(r.start, DateTime(2026, 11, 7));
      expect(r.end, DateTime(2026, 11, 13));
    });

    test('one day: the day before', () {
      final r = AdherenceData.previousPeriod(
        DateTime(2026, 11, 20),
        DateTime(2026, 11, 20),
      );
      expect(r.start, DateTime(2026, 11, 19));
      expect(r.end, DateTime(2026, 11, 19));
    });

    test('across a month and a year', () {
      final r = AdherenceData.previousPeriod(
        DateTime(2027, 1, 1),
        DateTime(2027, 1, 10),
      );
      expect(r.start, DateTime(2026, 12, 22));
      expect(r.end, DateTime(2026, 12, 31));
    });
  });
}
