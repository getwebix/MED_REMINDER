import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_data.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_screen.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/pharmacy_info_data.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/repositories/pharmacy_repository.dart';

InventoryItem stock(String id, String name, {bool known = true}) {
  return InventoryItem(
    id: id,
    medicationId: id,
    medicineName: name,
    strength: '',
    medicineType: MedicineType.tablet,
    remainingQuantity: known ? 20 : 0,
    packageQuantity: 60,
    unitsPerDay: 2,
    unitLabel: 'tablet',
    countKnown: known,
  );
}

PharmacyInfoData existing({bool primary = false, List<String>? linked}) {
  return PharmacyInfoData.fromPharmacy(
    Pharmacy(
      id: '77',
      memberId: 'p',
      name: 'Corner Pharmacy',
      phone: '+1 555 234 8890',
      address: '12 Main St',
      isPrimary: primary,
      linkedMedicationIds: linked ?? const ['a'],
    ),
  );
}

Future<List<AddEditPharmacyResult>> open(
  WidgetTester t, {
  PharmacyInfoData? pharmacy,
  List<InventoryItem> meds = const [],
  int count = 0,
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 1400),
  Future<void> Function(AddEditPharmacyResult)? onSave,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final saved = <AddEditPharmacyResult>[];
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AddEditPharmacyScreen(
        key: UniqueKey(),
        pharmacy: pharmacy,
        medications: meds,
        pharmacyCount: count,
        onSave: onSave ?? (r) async => saved.add(r),
      ),
    ),
  );
  await t.pump();
  return saved;
}

AppLocalizations l10nOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(AddEditPharmacyScreen)));

Finder f(String key) => find.byKey(Key(key));

Future<void> fill(
  WidgetTester t, {
  String name = 'Corner',
  String? phone,
}) async {
  await t.enterText(f('pharmacy-form-name'), name);
  await t.enterText(f('pharmacy-form-phone'), phone ?? '555 234 8890');
}

Future<void> save(WidgetTester t) async {
  final b = f('pharmacy-form-save');
  await t.ensureVisible(b);
  await t.pumpAndSettle();
  await t.tap(b);
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  pharmacyRepositoryTests();
  group('Words that are no longer claimed', () {
    testWidgets('no "Fulfillment Active", "Verified", automatic refills', (
      t,
    ) async {
      await open(t, pharmacy: existing(), meds: [stock('a', 'Aspirin')]);
      expect(find.textContaining('Fulfillment'), findsNothing);
      expect(find.text('Verified'), findsNothing);
      expect(find.textContaining('automatic refill'), findsNothing);
      expect(find.textContaining('Real-time'), findsNothing);
      expect(find.textContaining('Connected'), findsNothing);
    });

    testWidgets('says who can see the details, in plain words', (t) async {
      await open(t);
      expect(
        find.text('People who can see this profile can see these details too.'),
        findsOneWidget,
      );
    });
  });

  group('Validation', () {
    testWidgets('empty name and phone are explained', (t) async {
      final saved = await open(t);
      await save(t);
      expect(saved, isEmpty);
      expect(find.text('Enter the pharmacy name'), findsOneWidget);
      expect(find.text('Enter a phone number'), findsOneWidget);
    });

    testWidgets('a one-letter name and a short phone are explained', (t) async {
      final saved = await open(t);
      await fill(t, name: 'A', phone: '123');
      await save(t);
      expect(saved, isEmpty);
      expect(find.text('The name is too short'), findsOneWidget);
      expect(
        find.text('Enter a valid phone number (at least 7 digits)'),
        findsOneWidget,
      );
    });

    testWidgets('the phone takes only digits, + - ( ) and spaces', (t) async {
      await open(t);
      await t.enterText(f('pharmacy-form-phone'), '+1 (555) abc 234-8890');
      expect(
        t.widget<TextFormField>(f('pharmacy-form-phone')).controller!.text,
        '+1 (555)  234-8890',
      );
    });

    testWidgets('the fields stop at the most the rules accept', (t) async {
      await open(t);
      await t.enterText(f('pharmacy-form-name'), 'x' * 200);
      expect(
        t
            .widget<TextFormField>(f('pharmacy-form-name'))
            .controller!
            .text
            .length,
        AddEditPharmacyData.maxName,
      );
      await t.enterText(f('pharmacy-form-address'), 'y' * 400);
      expect(
        t
            .widget<TextFormField>(f('pharmacy-form-address'))
            .controller!
            .text
            .length,
        AddEditPharmacyData.maxAddress,
      );
    });
  });

  group('Primary pharmacy', () {
    testWidgets('the first pharmacy is primary and cannot be switched off', (
      t,
    ) async {
      final saved = await open(t, count: 0);
      final sw = t.widget<Switch>(
        find.descendant(
          of: f('pharmacy-form-primary'),
          matching: find.byType(Switch),
        ),
      );
      expect(sw.value, isTrue);
      expect(sw.onChanged, isNull);
      await fill(t);
      await save(t);
      expect(saved.single.isPrimary, isTrue);
    });

    testWidgets('a later pharmacy is not primary unless chosen', (t) async {
      final saved = await open(t, count: 1);
      var sw = t.widget<Switch>(
        find.descendant(
          of: f('pharmacy-form-primary'),
          matching: find.byType(Switch),
        ),
      );
      expect(sw.value, isFalse);
      await fill(t);
      await save(t);
      expect(saved.single.isPrimary, isFalse);
    });

    testWidgets('choosing primary is returned', (t) async {
      final saved = await open(t, count: 2);
      await t.tap(
        find.descendant(
          of: f('pharmacy-form-primary'),
          matching: find.byType(Switch),
        ),
      );
      await t.pump();
      await fill(t);
      await save(t);
      expect(saved.single.isPrimary, isTrue);
    });

    testWidgets('the current primary pharmacy is locked on, with a reason', (
      t,
    ) async {
      await open(t, pharmacy: existing(primary: true), count: 2);
      final sw = t.widget<Switch>(
        find.descendant(
          of: f('pharmacy-form-primary'),
          matching: find.byType(Switch),
        ),
      );
      expect(sw.value, isTrue);
      expect(sw.onChanged, isNull);
      expect(
        find.textContaining('make another pharmacy primary'),
        findsOneWidget,
      );
    });

    testWidgets('a non-primary pharmacy can be made primary', (t) async {
      final saved = await open(t, pharmacy: existing(), count: 2);
      await t.tap(
        find.descendant(
          of: f('pharmacy-form-primary'),
          matching: find.byType(Switch),
        ),
      );
      await t.pump();
      await save(t);
      expect(saved.single.isPrimary, isTrue);
      expect(saved.single.pharmacyId, '77');
    });
  });

  group('Medicines', () {
    testWidgets('the count is of the medicines shown, hidden links are kept', (
      t,
    ) async {
      final saved = await open(
        t,
        pharmacy: existing(linked: ['a', 'gone']),
        meds: [stock('a', 'Aspirin'), stock('b', 'Zinc')],
      );
      expect(textOf(t, 'pharmacy-form-count'), '1 selected');
      await t.tap(f('pharmacy-form-med-b'));
      await t.pump();
      expect(textOf(t, 'pharmacy-form-count'), '2 selected');
      await save(t);
      expect(saved.single.linkedMedicationIds.toSet(), {'a', 'b', 'gone'});
    });

    testWidgets('a medicine can be unlinked', (t) async {
      final saved = await open(
        t,
        pharmacy: existing(linked: ['a']),
        meds: [stock('a', 'Aspirin')],
      );
      await t.tap(f('pharmacy-form-med-a'));
      await t.pump();
      await save(t);
      expect(saved.single.linkedMedicationIds, isEmpty);
    });

    testWidgets('no medicines: says so', (t) async {
      await open(t);
      expect(find.text('No active medicines to link yet'), findsOneWidget);
    });

    testWidgets('a never-counted medicine shows "Count not set"', (t) async {
      await open(t, meds: [stock('a', 'Zinc', known: false)]);
      expect(find.text('Count not set'), findsOneWidget);
    });
  });

  group('Saving', () {
    testWidgets('a valid new pharmacy is trimmed and returned', (t) async {
      final saved = await open(t);
      await fill(t, name: '  Corner  ', phone: ' 555 234 8890 ');
      await save(t);
      await t.pumpAndSettle();
      expect(saved.single.name, 'Corner');
      expect(saved.single.phone, '555 234 8890');
      expect(saved.single.address, isNull);
      expect(saved.single.pharmacyId, isNull);
    });

    testWidgets(
      'a failed save keeps the form and says why, not the raw error',
      (t) async {
        await open(
          t,
          onSave: (_) async => throw const AppException(
            type: AppExceptionType.network,
            message: 'raw developer text',
          ),
        );
        await fill(t);
        await save(t);
        expect(
          find.textContaining('Could not save the pharmacy'),
          findsOneWidget,
        );
        expect(find.textContaining('raw developer'), findsNothing);
        expect(find.byType(AddEditPharmacyScreen), findsOneWidget);
      },
    );

    testWidgets('title says Add or Edit', (t) async {
      await open(t);
      expect(textOf(t, 'pharmacy-form-title'), 'Add Pharmacy');
      await open(t, pharmacy: existing());
      expect(textOf(t, 'pharmacy-form-title'), 'Edit Pharmacy');
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(
            t,
            pharmacy: existing(primary: true),
            meds: [
              stock('a', 'Aspirin 81 MG Oral Tablet extended long name'),
              stock('b', 'Zinc', known: false),
            ],
            count: 2,
            locale: Locale(code),
            screen: Size(width, 1400),
          );
          final l10n = l10nOf(t);
          expect(find.text(l10n.pharmacyFormEditTitle), findsOneWidget);
          expect(find.text(l10n.pharmacyFormName), findsOneWidget);
          expect(find.text(l10n.pharmacyFormPhone), findsOneWidget);
          expect(find.text(l10n.pharmacyFormPrimary), findsOneWidget);
          expect(find.text(l10n.pharmacyFormSave), findsOneWidget);
          expect(t.takeException(), isNull);
          // The error texts fit too.
          await t.enterText(f('pharmacy-form-name'), '');
          await t.enterText(f('pharmacy-form-phone'), '1');
          await save(t);
          expect(find.text(l10n.pharmacyFormErrNameEmpty), findsOneWidget);
          expect(find.text(l10n.pharmacyFormErrPhoneShort), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        pharmacy: existing(primary: true),
        meds: [stock('a', 'Aspirin')],
        screen: const Size(320, 1600),
      );
      expect(t.takeException(), isNull);
    });
  });
}

String textOf(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

void pharmacyRepositoryTests() {
  group('Pharmacy.fromMap dates', () {
    Map<String, dynamic> data(Object? updated, [Object? created]) => {
      'memberId': 'p',
      'name': 'Corner',
      'phone': '555',
      'isPrimary': true,
      'linkedMedicationIds': <String>[],
      'updatedAt': updated,
      'createdAt': created,
    };

    test('a server timestamp is read (this used to throw)', () {
      final p = Pharmacy.fromMap(
        'x',
        data(Timestamp.fromDate(DateTime(2026, 12, 5, 10)), Timestamp.now()),
      );
      expect(p.updatedAt, DateTime(2026, 12, 5, 10));
      expect(p.createdAt, isNotNull);
    });

    test('missing, text and plain dates are read too', () {
      expect(Pharmacy.fromMap('x', data(null)).updatedAt, isNull);
      expect(
        Pharmacy.fromMap('x', data('2026-12-05T10:00:00')).updatedAt,
        DateTime(2026, 12, 5, 10),
      );
      expect(
        Pharmacy.fromMap('x', data(DateTime(2026, 1, 2))).updatedAt,
        DateTime(2026, 1, 2),
      );
      expect(Pharmacy.fromMap('x', data(12345)).updatedAt, isNull);
    });
  });
}
