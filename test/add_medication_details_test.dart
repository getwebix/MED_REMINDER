import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/add_medication_details_parts.dart';
import 'package:med_remind_app/features/meds/add_medication_manual_screen.dart';
import 'package:med_remind_app/features/meds/med_card.dart';
import 'package:med_remind_app/features/meds/med_card_info.dart';
import 'package:med_remind_app/core/pill_color.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/drug.dart';
import 'package:med_remind_app/models/medication.dart';
import 'package:med_remind_app/models/schedule.dart';

final daily = Schedule(
  type: ScheduleType.daily,
  times: const ['08:00'],
  startDate: DateTime(2026, 12, 1),
);

Finder key(String k) => find.byKey(Key(k));

Future<List<Medication>> open(WidgetTester t, {Drug? drug}) async {
  t.view.physicalSize = const Size(900, 3200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final created = <Medication>[];
  await t.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AddMedicationManualScreen(
        profileId: 'p1',
        preselectedDrug: drug,
        initialSchedule: daily,
        uidProvider: () => 'u1',
        activeMedicineNames: (_) async => const [],
        allergenNames: (_) async => const [],
        onCreate: (m) async {
          created.add(m);
          return 'new';
        },
        onSetStock: (_, _, _) async {},
      ),
    ),
  );
  await t.pump();
  return created;
}

Future<void> save(WidgetTester t) async {
  await t.tap(key('med-form-save'));
  await t.pumpAndSettle();
}

void main() {
  group('strength', () {
    test('"500 MG" splits into amount and unit', () {
      expect(splitStrength('500 MG'), ('500', 'mg'));
      expect(splitStrength('0.5mcg'), ('0.5', 'mcg'));
      expect(splitStrength('10 %'), ('10', '%'));
    });

    test('anything else stays whole, with no unit', () {
      expect(splitStrength('500 MG / 5 ML'), ('500 MG / 5 ML', null));
      expect(splitStrength('12 puffs'), ('12 puffs', null));
      expect(splitStrength(null), ('', null));
    });

    test('joined back for saving', () {
      expect(joinStrength('500', 'mg'), '500 mg');
      expect(joinStrength('500', null), '500');
      expect(joinStrength('  ', 'mg'), isNull);
      expect(joinStrength('500 MG / 5 ML', 'mg'), '500 MG / 5 ML');
    });
  });

  test('stored forms map to a tile, unknown ones to none', () {
    expect(formTileOf('Oral Tablet'), MedicineType.tablet);
    expect(formTileOf('Extended Release Oral Capsule'), MedicineType.capsule);
    expect(formTileOf('Oral Solution'), MedicineType.liquid);
    expect(formTileOf('Injectable Solution'), MedicineType.injection);
    expect(formTileOf('Inhaler'), isNull);
    expect(formTileOf(''), isNull);
  });

  testWidgets('strength, unit, form and colour are saved', (t) async {
    final created = await open(t);
    await t.enterText(key('med-form-name'), 'Aspirin');
    await t.enterText(key('add-med-strength'), '75');
    await t.tap(key('add-med-unit-mg'));
    await t.tap(key('add-med-form-capsule'));
    await t.tap(key('add-med-color-yellow'));
    await t.pump();
    expect(find.text('Yellow'), findsOneWidget, reason: 'the chosen colour');
    await save(t);
    final m = created.single;
    expect(m.strength, '75 mg');
    expect(m.form, 'Capsule');
    expect(m.color, 'yellow');
  });

  testWidgets('tapping the chosen colour again clears it', (t) async {
    final created = await open(t);
    await t.enterText(key('med-form-name'), 'Aspirin');
    await t.tap(key('add-med-color-red'));
    await t.pump();
    await t.tap(key('add-med-color-red'));
    await t.pump();
    await save(t);
    expect(created.single.color, isNull);
  });

  testWidgets('a typed medicine has no catalog badge', (t) async {
    await open(t);
    await t.enterText(key('med-form-name'), 'Aspirin');
    await t.pump();
    expect(key('add-med-catalog-badge'), findsNothing);
    expect(key('add-med-catalog-match'), findsNothing);
  });

  testWidgets('a catalog medicine shows the match and its other names, '
      'until the name is changed', (t) async {
    await open(
      t,
      drug: const Drug(
        rxcui: '861007',
        name: 'Metformin 500 MG',
        nameLower: 'metformin 500 mg',
        termType: 'SCD',
        strength: '500 MG',
        doseForm: 'Oral Tablet',
        synonyms: ['Glucophage'],
      ),
    );
    expect(key('add-med-catalog-badge'), findsOneWidget);
    expect(find.textContaining('Glucophage'), findsOneWidget);
    // Filled from the catalog: amount, unit chip and the tablet tile.
    expect(
      t.widget<TextField>(key('add-med-strength')).controller!.text,
      '500',
    );
    await t.enterText(key('med-form-name'), 'Something else');
    await t.pump();
    expect(key('add-med-catalog-badge'), findsNothing);
  });

  test('an edit keeps the colour', () {
    final m = Medication(
      id: 'm',
      profileId: 'p',
      name: 'A',
      color: 'blue',
      schedule: daily,
      createdAt: DateTime(2026),
      createdBy: 'u',
      updatedAt: DateTime(2026),
      updatedBy: 'u',
    );
    final e = m.edited(
      name: 'B',
      strength: null,
      form: null,
      doseAmount: null,
      doseUnit: null,
      instructions: null,
      schedule: daily,
      updatedAt: DateTime(2026),
      updatedBy: 'u',
    );
    expect(e.color, 'blue');
    expect(Medication.fromJson(e.toJson()).color, 'blue');
  });

  testWidgets('the unit chips sit in one row', (t) async {
    await open(t);
    final mg = t.getCenter(key('add-med-unit-mg'));
    final pct = t.getCenter(key('add-med-unit-%'));
    expect(pct.dy, mg.dy);
    expect(t.getSize(key('add-med-unit-mg')).height, greaterThanOrEqualTo(48));
  });

  for (final color in [PillColor.yellow, null]) {
    testWidgets('the medicine card shows the colour dot: $color', (t) async {
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MedicineCardContent(
              medicine: MedCardData(
                id: 'm1',
                name: 'Paracetamol',
                dose: '500 mg',
                type: MedicineType.tablet,
                frequency: 'Daily',
                info: const MedCardInfo(),
                asOf: DateTime(2026, 12, 10),
                isArchived: false,
                color: color,
              ),
            ),
          ),
        ),
      );
      expect(
        key('med-card-color-m1'),
        color == null ? findsNothing : findsOneWidget,
      );
    });
  }
}
