import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_data.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_screen.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/features/meds/pharmacy_info_screen.dart';
import 'package:med_remind_app/features/meds/pharmacy_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/repositories/pharmacy_repository.dart';

InventoryItem stock(
  String id,
  String name, {
  int remaining = 4,
  double perDay = 2,
  bool known = true,
}) {
  return InventoryItem(
    id: id,
    medicationId: id,
    medicineName: name,
    strength: '',
    medicineType: MedicineType.tablet,
    remainingQuantity: remaining,
    packageQuantity: 60,
    unitsPerDay: perDay,
    unitLabel: 'tablet',
    countKnown: known,
  );
}

class FakeStock implements InventorySource {
  FakeStock(this.items);

  final List<InventoryItem> items;

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    yield items;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) async {}
}

class FakePharmacies implements PharmacySource {
  FakePharmacies(this.list);

  final List<Pharmacy> list;

  @override
  Stream<List<Pharmacy>> watch(String profileId) async* {
    yield list;
  }

  @override
  Future<void> save(String profileId, AddEditPharmacyResult result) async {}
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

final weekHours = [
  {
    'label': 'Mon–Fri',
    'openTime': '9:00 AM',
    'closeTime': '9:00 PM',
    'isClosed': false,
  },
  {'label': 'Saturday', 'openTime': '', 'closeTime': '', 'isClosed': true},
];

// 7 Dec 2026 is a Monday.
DateTime monday10() => DateTime(2026, 12, 7, 10);
DateTime monday22() => DateTime(2026, 12, 7, 22);

Future<void> open(
  WidgetTester t,
  List<Pharmacy> pharmacies, {
  List<InventoryItem> items = const [],
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 900),
  DateTime Function()? clock,
  String? pharmacyId,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PharmacyInfoScreen(
        key: UniqueKey(),
        profileId: 'p',
        pharmacyId: pharmacyId,
        pharmacySource: FakePharmacies(pharmacies),
        inventorySource: FakeStock(items),
        openUri: (_) async => true,
        clock: clock ?? monday10,
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

AppLocalizations l10nOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(PharmacyInfoScreen)));

String textOf(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  group('Words that are no longer claimed', () {
    testWidgets(
      'no "Direct Pharmacy Line", "Standard Hours", "Prescriptions"',
      (t) async {
        await open(
          t,
          [
            pharmacy(
              '1',
              'Corner',
              primary: true,
              linked: ['a'],
              hours: weekHours,
            ),
          ],
          items: [stock('a', 'Aspirin')],
        );
        expect(find.textContaining('Direct Pharmacy'), findsNothing);
        expect(find.textContaining('Standard Hours'), findsNothing);
        expect(find.textContaining('Prescription'), findsNothing);
      },
    );

    testWidgets('linked count is about medicines', (t) async {
      await open(
        t,
        [
          pharmacy('1', 'Corner', primary: true, linked: ['a', 'b']),
        ],
        items: [stock('a', 'Aspirin'), stock('b', 'Zinc')],
      );
      expect(textOf(t, 'pharmacy-linked-count'), '2 medicines');
    });

    testWidgets('one linked medicine says 1 medicine', (t) async {
      await open(
        t,
        [
          pharmacy('1', 'Corner', primary: true, linked: ['a']),
        ],
        items: [stock('a', 'Aspirin')],
      );
      expect(textOf(t, 'pharmacy-linked-count'), '1 medicine');
    });
  });

  group('Linked medicines and low stock', () {
    testWidgets('low stock with a known use quotes the days', (t) async {
      await open(
        t,
        [
          pharmacy('1', 'Corner', primary: true, linked: ['a']),
        ],
        items: [stock('a', 'Aspirin', remaining: 4, perDay: 2)],
      );
      expect(
        textOf(t, 'pharmacy-low-message'),
        'Aspirin needs a refill in 2 days.',
      );
    });

    testWidgets('low stock with no known use does not say "in 0 days"', (
      t,
    ) async {
      await open(
        t,
        [
          pharmacy('1', 'Corner', primary: true, linked: ['a']),
        ],
        items: [stock('a', 'Aspirin', remaining: 0, perDay: 0)],
      );
      expect(textOf(t, 'pharmacy-low-message'), 'Aspirin is running low.');
    });

    testWidgets('a never-counted medicine has no LOW / OK badge', (t) async {
      await open(
        t,
        [
          pharmacy('1', 'Corner', primary: true, linked: ['a']),
        ],
        items: [stock('a', 'Zinc', remaining: 0, known: false)],
      );
      expect(find.text('OK'), findsNothing);
      expect(find.text('LOW'), findsNothing);
      expect(find.text('Count not set'), findsOneWidget);
    });
  });

  group('Contact', () {
    testWidgets('no phone saved: no Call button', (t) async {
      await open(t, [pharmacy('1', 'Corner', primary: true, phone: '')]);
      expect(find.byKey(const Key('pharmacy-call')), findsNothing);
      expect(find.byKey(const Key('pharmacy-directions')), findsOneWidget);
    });

    testWidgets('neither phone nor address: no buttons at all', (t) async {
      await open(t, [
        pharmacy('1', 'Corner', primary: true, phone: '', address: null),
      ]);
      expect(find.byKey(const Key('pharmacy-call')), findsNothing);
      expect(find.byKey(const Key('pharmacy-directions')), findsNothing);
    });
  });

  group('Several pharmacies', () {
    testWidgets('chips switch between them', (t) async {
      await open(t, [
        pharmacy('1', 'Corner', primary: true),
        pharmacy('2', 'Side Street'),
      ]);
      expect(textOf(t, 'pharmacy-name'), 'Corner');
      await t.tap(find.byKey(const Key('pharmacy-chip-2')));
      await t.pump();
      expect(textOf(t, 'pharmacy-name'), 'Side Street');
    });

    testWidgets('one pharmacy: no chips', (t) async {
      await open(t, [pharmacy('1', 'Corner', primary: true)]);
      expect(find.byType(ChoiceChip), findsNothing);
    });

    testWidgets('Add another pharmacy opens the form', (t) async {
      await open(t, [pharmacy('1', 'Corner', primary: true)]);
      final button = find.byKey(const Key('pharmacy-add-another'));
      await t.ensureVisible(button);
      await t.pump();
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.byType(AddEditPharmacyScreen), findsOneWidget);
    });
  });

  group('Open or closed', () {
    testWidgets('open by the saved hours', (t) async {
      await open(t, [pharmacy('1', 'Corner', primary: true, hours: weekHours)]);
      expect(textOf(t, 'pharmacy-open-status'), 'Open until 9:00 PM');
      expect(find.text('OPEN NOW'), findsOneWidget);
    });

    testWidgets('closed after the saved hours', (t) async {
      await open(t, [
        pharmacy('1', 'Corner', primary: true, hours: weekHours),
      ], clock: monday22);
      expect(textOf(t, 'pharmacy-open-status'), 'Closed');
      expect(find.text('CLOSED'), findsOneWidget);
    });

    testWidgets('hours are listed in the card, closed days say so', (t) async {
      await open(t, [pharmacy('1', 'Corner', primary: true, hours: weekHours)]);
      expect(find.text('OPENING HOURS'), findsOneWidget);
      expect(find.text('9:00 AM – 9:00 PM'), findsOneWidget);
      expect(find.text('Closed'), findsWidgets);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(
            t,
            [
              pharmacy(
                '1',
                'A pharmacy with a rather long name',
                primary: true,
                linked: ['a', 'b'],
                hours: weekHours,
                address: '12 Main Street, Some Long District, A Big City',
              ),
              pharmacy('2', 'Second one'),
            ],
            items: [
              stock('a', 'Aspirin', remaining: 4),
              stock('b', 'Zinc', remaining: 0, known: false),
            ],
            locale: Locale(code),
            screen: Size(width, 900),
          );
          final l10n = l10nOf(t);
          expect(find.text(l10n.pharmacyTitle), findsOneWidget);
          expect(find.text(l10n.pharmacyOpenNowBadge), findsOneWidget);
          expect(find.text(l10n.pharmacyCall), findsOneWidget);
          expect(find.text(l10n.pharmacyDirections), findsOneWidget);
          expect(
            find.text(l10n.pharmacyLinkedTitle.toUpperCase()),
            findsOneWidget,
          );
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        t,
        [
          pharmacy(
            '1',
            'A pharmacy with a rather long name',
            primary: true,
            linked: ['a'],
            hours: weekHours,
          ),
        ],
        items: [stock('a', 'Aspirin')],
        screen: const Size(320, 900),
      );
      expect(t.takeException(), isNull);
    });
  });
}
