import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_data.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_screen.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_screen.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/features/meds/pharmacy_info_data.dart';
import 'package:med_remind_app/features/meds/pharmacy_info_screen.dart';
import 'package:med_remind_app/features/meds/pharmacy_source.dart';
import 'package:med_remind_app/features/meds/refill_alert_detail_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/repositories/pharmacy_repository.dart';

// ---------------------------------------------------------------- fakes

InventoryItem item(
  String id,
  String name, {
  int remaining = 20,
  int package = 60,
  double perDay = 2,
  String unit = 'tablet',
  bool known = true,
}) {
  return InventoryItem(
    id: id,
    medicationId: id,
    medicineName: name,
    strength: '500mg',
    medicineType: MedicineType.tablet,
    remainingQuantity: remaining,
    packageQuantity: package,
    unitsPerDay: perDay,
    unitLabel: unit,
    countKnown: known,
  );
}

class FakeInventory implements InventorySource {
  FakeInventory(this.items);

  List<InventoryItem> items;
  Object? watchError;
  Object? saveError;
  final saved = <Map<String, Object?>>[];
  var watchCalls = 0;

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    watchCalls++;
    if (watchError != null) throw watchError!;
    yield items;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) async {
    if (saveError != null) throw saveError!;
    saved.add({
      'profileId': profileId,
      'medicationId': item.medicationId,
      'newQuantity': newQuantity,
      'reason': reason,
    });
  }
}

Pharmacy pharmacy(
  String id,
  String name, {
  String phone = '+1 555 234 8890',
  String? address = '12 Main St',
  bool primary = false,
  List<String> linked = const [],
  List<Map<String, dynamic>>? hours,
}) {
  return Pharmacy(
    id: id,
    memberId: 'p',
    name: name,
    phone: phone,
    address: address,
    isPrimary: primary,
    linkedMedicationIds: linked,
    openingHours: hours,
  );
}

class FakePharmacies implements PharmacySource {
  FakePharmacies(this.list);

  List<Pharmacy> list;
  Object? watchError;
  Object? saveError;
  final saves = <AddEditPharmacyResult>[];

  @override
  Stream<List<Pharmacy>> watch(String profileId) async* {
    if (watchError != null) throw watchError!;
    yield list;
  }

  @override
  Future<void> save(String profileId, AddEditPharmacyResult result) async {
    if (saveError != null) throw saveError!;
    saves.add(result);
  }
}

Widget host(Widget child, {Locale? locale, double textScale = 1.0}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: c!,
    ),
    home: child,
  );
}

Future<void> show(
  WidgetTester t,
  Widget screen, {
  double w = 390,
  double h = 844,
  Locale? locale,
  double textScale = 1.0,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(host(screen, locale: locale, textScale: textScale));
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  // ============================================================ Inventory
  group('Inventory screen', () {
    InventoryScreen screen(FakeInventory src) =>
        InventoryScreen(source: src, profileId: 'p');

    testWidgets('shows the real list, with counts', (t) async {
      final src = FakeInventory([
        item('a', 'Aspirin', remaining: 4),
        item('b', 'Zinc', remaining: 90),
      ]);
      await show(t, screen(src));
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(find.textContaining('Zinc'), findsOneWidget);
      expect(find.textContaining('2 Medications'), findsOneWidget);
      // No sample medicines are ever shown.
      expect(find.textContaining('Metformin'), findsNothing);
      expect(find.textContaining('Amoxicillin'), findsNothing);
    });

    testWidgets('no medications: says so', (t) async {
      await show(t, screen(FakeInventory([])));
      expect(find.byKey(const Key('inventory-empty')), findsOneWidget);
      expect(find.textContaining('Metformin'), findsNothing);
    });

    testWidgets('a failed read shows Try again, and retry reads again', (
      t,
    ) async {
      final src = FakeInventory([item('a', 'Aspirin')])
        ..watchError = const AppException(
          type: AppExceptionType.network,
          message: 'x',
        );
      await show(t, screen(src));
      expect(find.byKey(const Key('inventory-retry')), findsOneWidget);

      src.watchError = null;
      await t.tap(find.byKey(const Key('inventory-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(src.watchCalls, 2);
      expect(find.textContaining('Aspirin'), findsOneWidget);
    });

    testWidgets('the filter chips are chips, not full-width bars', (t) async {
      await show(t, screen(FakeInventory([item('a', 'Aspirin')])));
      final all = t.getSize(find.text('All').first);
      expect(all.width, lessThan(120));
      final chip = t.getRect(
        find
            .ancestor(
              of: find.text('Low Stock').first,
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(chip.width, lessThan(250));
    });

    testWidgets('the Low Stock filter keeps only low stock', (t) async {
      final src = FakeInventory([
        item('a', 'Aspirin', remaining: 4),
        item('b', 'Zinc', remaining: 90),
      ]);
      await show(t, screen(src));
      await t.tap(find.text('Low Stock').first);
      await t.pump();
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(find.textContaining('Zinc'), findsNothing);
    });

    testWidgets('adjusting a count SAVES it (with the new number)', (t) async {
      final src = FakeInventory([item('a', 'Aspirin', remaining: 4)]);
      await show(t, screen(src));

      await t.tap(find.text('Adjust Count').first);
      await t.pumpAndSettle();
      await t.tap(find.textContaining('After refill'));
      await t.pump();
      await t.tap(find.text('Save Count'));
      await t.pumpAndSettle();

      expect(src.saved, hasLength(1));
      expect(src.saved.single['medicationId'], 'a');
      expect(src.saved.single['newQuantity'], 60);
      expect(src.saved.single['profileId'], 'p');
      expect(find.textContaining('count updated to 60'), findsOneWidget);
    });

    testWidgets('a failed save says so and keeps the old list', (t) async {
      final src = FakeInventory([item('a', 'Aspirin', remaining: 4)])
        ..saveError = const AppException(
          type: AppExceptionType.network,
          message: 'raw developer text',
        );
      await show(t, screen(src));

      await t.tap(find.text('Adjust Count').first);
      await t.pumpAndSettle();
      await t.tap(find.textContaining('After refill'));
      await t.pump();
      await t.tap(find.text('Save Count'));
      await t.pumpAndSettle();

      expect(
        find.textContaining('Could not save the new count'),
        findsOneWidget,
      );
      expect(find.textContaining('raw developer'), findsNothing);
      expect(find.textContaining('count updated'), findsNothing);
      expect(find.textContaining('Aspirin'), findsOneWidget);
    });

    testWidgets('a never-set count says so, with no LOW / OK claim', (t) async {
      final src = FakeInventory([
        item('a', 'Aspirin', remaining: 0, known: false),
      ]);
      await show(t, screen(src));
      expect(find.text('Count not set'), findsOneWidget);
      expect(find.byKey(const Key('inventory-set-count')), findsOneWidget);
      expect(find.text('LOW'), findsNothing);
      // The only 'OK' is the filter chip, not a status on the card.
      expect(find.text('OK'), findsOneWidget);
      expect(find.textContaining('0 tablets'), findsNothing);
      expect(find.textContaining('1 LOW STOCK'), findsNothing);
    });

    testWidgets('Set count opens the count sheet and saves', (t) async {
      final src = FakeInventory([
        item('a', 'Aspirin', remaining: 0, known: false),
      ]);
      await show(t, screen(src));
      await t.tap(find.byKey(const Key('inventory-set-count')));
      await t.pumpAndSettle();
      await t.tap(find.textContaining('After refill'));
      await t.pump();
      await t.tap(find.text('Save Count'));
      await t.pumpAndSettle();
      expect(src.saved.single['newQuantity'], 60);
    });

    testWidgets('there is no "auto-sync pending" promise any more', (t) async {
      await show(t, screen(FakeInventory([item('a', 'Aspirin')])));
      expect(find.textContaining('Auto-Sync'), findsNothing);
      expect(find.textContaining('integration pending'), findsNothing);
    });

    for (final size in [
      const Size(320, 568),
      const Size(844, 390),
      const Size(768, 1024),
    ]) {
      testWidgets('no overflow at ${size.width}x${size.height}', (t) async {
        final src = FakeInventory([
          item(
            'a',
            'Aspirin and a very long medicine name 500mg',
            remaining: 4,
          ),
          item('b', 'Zinc', remaining: 90),
        ]);
        await show(t, screen(src), w: size.width, h: size.height);
        expect(t.takeException(), isNull);
      });
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: no overflow with big text', (t) async {
        final src = FakeInventory([item('a', 'Aspirin', remaining: 4)]);
        await show(
          t,
          screen(src),
          w: 320,
          h: 568,
          locale: Locale(code),
          textScale: 1.5,
        );
        expect(t.takeException(), isNull);
      });
    }
  });

  // ============================================================ Pharmacy info
  group('Pharmacy details screen', () {
    PharmacyInfoScreen screen(
      FakePharmacies p,
      FakeInventory i, {
      List<Uri>? opened,
      bool openOk = true,
    }) => PharmacyInfoScreen(
      pharmacySource: p,
      inventorySource: i,
      profileId: 'p',
      openUri: (uri) async {
        opened?.add(uri);
        return openOk;
      },
    );

    testWidgets('no pharmacy: an empty state with Add Pharmacy', (t) async {
      await show(t, screen(FakePharmacies([]), FakeInventory([])));
      expect(find.byKey(const Key('pharmacy-empty')), findsOneWidget);
      expect(find.byKey(const Key('pharmacy-add')), findsOneWidget);
      expect(find.textContaining('Green Cross'), findsNothing);
    });

    testWidgets('shows the primary pharmacy, not a sample one', (t) async {
      final p = FakePharmacies([
        pharmacy('1', 'Side Street Chemist'),
        pharmacy('2', 'Corner Pharmacy', primary: true),
      ]);
      await show(t, screen(p, FakeInventory([])));
      // The primary one is shown; the other is only a chip to switch to.
      expect(
        t.widget<Text>(find.byKey(const Key('pharmacy-name'))).data,
        'Corner Pharmacy',
      );
      expect(find.textContaining('Green Cross'), findsNothing);
      expect(find.textContaining('124 Maple'), findsNothing);
    });

    testWidgets('a pharmacy without hours shows no open / closed claim', (
      t,
    ) async {
      final p = FakePharmacies([pharmacy('1', 'Corner', primary: true)]);
      await show(t, screen(p, FakeInventory([])));
      expect(find.text('CLOSED'), findsNothing);
      expect(find.text('OPEN NOW'), findsNothing);
      expect(find.textContaining('OPENING HOURS'), findsNothing);
    });

    testWidgets('with hours, the hours are listed', (t) async {
      final p = FakePharmacies([
        pharmacy(
          '1',
          'Corner',
          primary: true,
          hours: [
            {
              'label': 'Mon–Fri',
              'openTime': '8:00 AM',
              'closeTime': '9:00 PM',
              'isClosed': false,
            },
          ],
        ),
      ]);
      await show(t, screen(p, FakeInventory([])));
      expect(find.text('OPENING HOURS'), findsOneWidget);
    });

    testWidgets('lists only the medicines linked to this pharmacy', (t) async {
      final p = FakePharmacies([
        pharmacy('1', 'Corner', primary: true, linked: ['a']),
      ]);
      final i = FakeInventory([item('a', 'Aspirin'), item('b', 'Zinc')]);
      await show(t, screen(p, i));
      expect(find.textContaining('Aspirin'), findsOneWidget);
      expect(find.textContaining('Zinc'), findsNothing);
    });

    testWidgets('Call opens the phone with only the digits', (t) async {
      final opened = <Uri>[];
      final p = FakePharmacies([pharmacy('1', 'Corner', primary: true)]);
      await show(t, screen(p, FakeInventory([]), opened: opened));

      await t.tap(find.text('Call').first);
      await t.pump();
      expect(opened.single.scheme, 'tel');
      expect(opened.single.path, '+15552348890');
    });

    testWidgets('Call that cannot open says so', (t) async {
      final p = FakePharmacies([pharmacy('1', 'Corner', primary: true)]);
      await show(t, screen(p, FakeInventory([]), openOk: false));
      await t.tap(find.text('Call').first);
      await t.pump();
      expect(
        find.textContaining('Could not open the phone app'),
        findsOneWidget,
      );
    });

    testWidgets('Directions opens maps with the name and address', (t) async {
      final opened = <Uri>[];
      final p = FakePharmacies([pharmacy('1', 'Corner', primary: true)]);
      await show(t, screen(p, FakeInventory([]), opened: opened));

      await t.tap(find.text('Directions').first);
      await t.pump();
      expect(opened.single.host, 'www.google.com');
      expect(opened.single.queryParameters['query'], 'Corner, 12 Main St');
    });

    testWidgets('no address: no Directions button that cannot work', (t) async {
      final p = FakePharmacies([
        pharmacy('1', 'Corner', primary: true, address: null),
      ]);
      await show(t, screen(p, FakeInventory([])));

      expect(find.text('Directions'), findsNothing);
      expect(find.byKey(const Key('pharmacy-call')), findsOneWidget);
    });

    testWidgets('a failed read shows Try again', (t) async {
      final p = FakePharmacies([])
        ..watchError = const AppException(
          type: AppExceptionType.network,
          message: 'x',
        );
      await show(t, screen(p, FakeInventory([])));
      expect(find.byKey(const Key('pharmacy-retry')), findsOneWidget);
    });
  });

  // ============================================================ Add / edit
  group('Add / edit pharmacy screen', () {
    Widget form({
      required PharmacySaver onSave,
      PharmacyInfoData? existing,
      List<InventoryItem> meds = const [],
    }) => AddEditPharmacyScreen(
      pharmacy: existing,
      medications: meds,
      onSave: onSave,
    );

    Finder field(int i) => find.byType(TextFormField).at(i);

    Future<void> tapSave(WidgetTester t) async {
      final save = find.byKey(const Key('pharmacy-form-save'));
      await t.ensureVisible(save);
      await t.pumpAndSettle();
      await t.tap(save);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
    }

    testWidgets('an empty form is not saved', (t) async {
      final saved = <AddEditPharmacyResult>[];
      await show(t, form(onSave: (r) async => saved.add(r)));
      await tapSave(t);
      expect(saved, isEmpty);
      expect(find.text('Enter the pharmacy name'), findsWidgets);
      expect(find.text('Enter a phone number'), findsWidgets);
    });

    testWidgets('a valid form saves and closes', (t) async {
      final saved = <AddEditPharmacyResult>[];
      await show(
        t,
        form(onSave: (r) async => saved.add(r), meds: [item('a', 'Aspirin')]),
      );
      await t.enterText(field(0), '  Corner Pharmacy ');
      await t.enterText(field(1), '555 234 8890');
      await tapSave(t);
      await t.pumpAndSettle();

      expect(saved.single.name, 'Corner Pharmacy');
      expect(saved.single.pharmacyId, isNull, reason: 'a new pharmacy');
      expect(saved.single.phone, '555 234 8890');
    });

    testWidgets('editing keeps the pharmacy id', (t) async {
      final saved = <AddEditPharmacyResult>[];
      final existing = PharmacyInfoData.fromPharmacy(
        pharmacy('77', 'Corner', primary: true),
      );
      await show(
        t,
        form(onSave: (r) async => saved.add(r), existing: existing),
      );
      await tapSave(t);
      await t.pumpAndSettle();
      expect(saved.single.pharmacyId, '77');
    });

    testWidgets('a failed save keeps the form open and says why', (t) async {
      await show(
        t,
        form(
          onSave: (_) async => throw const AppException(
            type: AppExceptionType.network,
            message: 'raw developer text',
          ),
        ),
      );
      await t.enterText(field(0), 'Corner');
      await t.enterText(field(1), '555 234 8890');
      await tapSave(t);

      expect(
        find.textContaining('Could not save the pharmacy'),
        findsOneWidget,
      );
      expect(find.textContaining('raw developer'), findsNothing);
      expect(find.byType(AddEditPharmacyScreen), findsOneWidget);
    });
  });

  // ============================================================ Refill
  group('Refill alert screen', () {
    RefillAlertDetailScreen screen(
      FakeInventory i,
      FakePharmacies p, {
      InventoryItem? it,
      List<Uri>? opened,
    }) => RefillAlertDetailScreen(
      inventoryItem: it ?? item('a', 'Aspirin', remaining: 4),
      profileId: 'p',
      inventorySource: i,
      pharmacySource: p,
      openUri: (uri) async {
        opened?.add(uri);
        return true;
      },
    );

    testWidgets('Mark as Refilled saves a full package with reason refill', (
      t,
    ) async {
      final i = FakeInventory([]);
      await show(t, screen(i, FakePharmacies([])));

      final button = find.text('Mark as Refilled');
      await t.ensureVisible(button);
      await t.pump();
      await t.tap(button);
      await t.pumpAndSettle();

      expect(i.saved.single['newQuantity'], 60);
      expect(i.saved.single['reason'], 'refill');
      expect(i.saved.single['medicationId'], 'a');
    });

    testWidgets('a failed refill save says so and stays', (t) async {
      final i = FakeInventory([])
        ..saveError = const AppException(
          type: AppExceptionType.network,
          message: 'raw developer text',
        );
      await show(t, screen(i, FakePharmacies([])));

      final button = find.text('Mark as Refilled');
      await t.ensureVisible(button);
      await t.pump();
      await t.tap(button);
      await t.pumpAndSettle();

      expect(find.textContaining('Could not save the refill'), findsOneWidget);
      expect(find.textContaining('raw developer'), findsNothing);
      expect(find.byType(RefillAlertDetailScreen), findsOneWidget);
    });

    testWidgets('no pharmacy: says so, and offers no Call button', (t) async {
      await show(t, screen(FakeInventory([]), FakePharmacies([])));
      expect(find.text('No pharmacy saved'), findsOneWidget);
      expect(find.text('Call Pharmacy'), findsNothing);
      expect(find.textContaining('Green Cross'), findsNothing);
    });

    testWidgets('the pharmacy that supplies the medicine is shown + callable', (
      t,
    ) async {
      final opened = <Uri>[];
      final p = FakePharmacies([
        pharmacy('1', 'Primary One', primary: true),
        pharmacy('2', 'Supplier Two', linked: ['a']),
      ]);
      await show(t, screen(FakeInventory([]), p, opened: opened));
      expect(find.text('Supplier Two'), findsOneWidget);

      final call = find.text('Call Pharmacy');
      await t.ensureVisible(call);
      await t.pump();
      await t.tap(call);
      await t.pump();
      expect(opened.single.scheme, 'tel');
    });

    testWidgets('there is no snooze button that does nothing', (t) async {
      await show(t, screen(FakeInventory([]), FakePharmacies([])));
      expect(find.textContaining('Snooze'), findsNothing);
    });

    testWidgets('no overflow on a small phone with big text', (t) async {
      await show(
        t,
        screen(
          FakeInventory([]),
          FakePharmacies([
            pharmacy('1', 'A pharmacy with a very long name', primary: true),
          ]),
        ),
        w: 320,
        h: 568,
        textScale: 1.5,
      );
      expect(t.takeException(), isNull);
    });
  });

  // ============================================================ pure picks
  group('pickPharmacy / pharmacyForMedication', () {
    final list = [
      pharmacy('1', 'First'),
      pharmacy('2', 'Second', primary: true, linked: ['x']),
      pharmacy('3', 'Third', linked: ['y']),
    ];

    test('the one asked for, else primary, else first', () {
      expect(pickPharmacy(list, id: '3')!.id, '3');
      expect(pickPharmacy(list, id: 'nope')!.id, '2');
      expect(pickPharmacy(list)!.id, '2');
      expect(pickPharmacy([pharmacy('9', 'Only')])!.id, '9');
      expect(pickPharmacy(const []), isNull);
    });

    test('the pharmacy that lists the medicine, else the primary', () {
      expect(pharmacyForMedication(list, 'y')!.id, '3');
      expect(pharmacyForMedication(list, 'unknown')!.id, '2');
      expect(pharmacyForMedication(const [], 'y'), isNull);
    });
  });

  group('PharmacyInfoData.fromPharmacy', () {
    test('keeps name, phone, address, primary and links', () {
      final d = PharmacyInfoData.fromPharmacy(
        pharmacy('1', 'Corner', primary: true, linked: ['a', 'b']),
      );
      expect(d.name, 'Corner');
      expect(d.address, '12 Main St');
      expect(d.isPrimary, isTrue);
      expect(d.linkedMedicationIds, ['a', 'b']);
      expect(d.hasOpeningHours, isFalse);
    });

    test('a blank address is no address; blank-label hours are dropped', () {
      final d = PharmacyInfoData.fromPharmacy(
        pharmacy(
          '1',
          'Corner',
          address: '   ',
          hours: [
            {'label': '', 'openTime': '8:00 AM', 'closeTime': '9:00 PM'},
            {
              'label': 'Saturday',
              'openTime': '9:00 AM',
              'closeTime': '6:00 PM',
              'isClosed': false,
            },
          ],
        ),
      );
      expect(d.address, isNull);
      expect(d.openingHours.map((h) => h.label), ['Saturday']);
    });
  });
}
