import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/add_edit_pharmacy_data.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/features/meds/pharmacy_source.dart';
import 'package:med_remind_app/features/meds/refill_alert_detail_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/repositories/pharmacy_repository.dart';

InventoryItem stock({
  int remaining = 4,
  int package = 60,
  double perDay = 2,
  bool known = true,
}) {
  return InventoryItem(
    id: 'a',
    medicationId: 'a',
    medicineName: 'Aspirin',
    strength: '81 MG',
    medicineType: MedicineType.tablet,
    remainingQuantity: remaining,
    packageQuantity: package,
    unitsPerDay: perDay,
    unitLabel: 'tablet',
    countKnown: known,
  );
}

class FakeStock implements InventorySource {
  FakeStock([this.initial = const []]);

  final List<InventoryItem> initial;
  Duration saveDelay = Duration.zero;
  final saved = <Map<String, Object?>>[];
  final controller = StreamController<List<InventoryItem>>.broadcast();

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    yield initial;
    yield* controller.stream;
  }

  @override
  Future<void> setCount({
    required String profileId,
    required InventoryItem item,
    required int newQuantity,
    String reason = 'manual_adjustment',
  }) async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    saved.add({'newQuantity': newQuantity, 'reason': reason});
  }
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

Pharmacy pharmacy() => Pharmacy(
  id: '1',
  memberId: 'p',
  name: 'Green Cross',
  phone: '+1 555 234 8890',
  address: '12 Main St',
  isPrimary: true,
  linkedMedicationIds: const [],
);

Future<FakeStock> open(
  WidgetTester t,
  InventoryItem item, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 844),
  FakeStock? source,
  bool withPharmacy = true,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final fake = source ?? FakeStock();
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RefillAlertDetailScreen(
        key: UniqueKey(),
        inventoryItem: item,
        profileId: 'p',
        inventorySource: fake,
        pharmacySource: FakePharmacies(withPharmacy ? [pharmacy()] : []),
        openUri: (_) async => true,
        clock: () => DateTime(2026, 12, 5, 10),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return fake;
}

AppLocalizations l10nOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(RefillAlertDetailScreen)));

String textOf(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

Future<void> tapMark(WidgetTester t) async {
  final button = find.byKey(const Key('refill-mark'));
  await t.ensureVisible(button);
  await t.pump();
  await t.tap(button);
}

void main() {
  group('What it shows', () {
    testWidgets('the stock, the run-out day and the pharmacy', (t) async {
      await open(t, stock());
      expect(find.text('Refill Alert Detail'), findsOneWidget);
      expect(textOf(t, 'refill-count'), '4');
      expect(find.text('tablets remaining'), findsOneWidget);
      expect(textOf(t, 'refill-status'), 'Running low on supply');
      // 4 tablets at 2 a day from 5 Dec 2026: 7 Dec.
      expect(textOf(t, 'refill-run-out'), contains('Dec 7, 2026'));
      expect(find.text('Green Cross'), findsOneWidget);
      expect(find.text('YOUR PHARMACY'), findsOneWidget);
    });

    testWidgets('no daily use: no made-up run-out day', (t) async {
      await open(t, stock(perDay: 0, remaining: 4));
      expect(textOf(t, 'refill-run-out'), l10nOf(t).refillRunOutUnknown);
    });

    testWidgets('a count that was never set is not shown as 0', (t) async {
      await open(t, stock(known: false, remaining: 0));
      expect(textOf(t, 'refill-count'), '—');
      expect(textOf(t, 'refill-status'), 'Count not set');
      expect(textOf(t, 'refill-run-out'), l10nOf(t).refillRunOutUnknown);
    });

    testWidgets('the stock is live', (t) async {
      final src = await open(t, stock());
      await t.pumpAndSettle();
      src.controller.add([stock(remaining: 50)]);
      await t.pump();
      await t.pump();
      expect(textOf(t, 'refill-count'), '50');
      expect(textOf(t, 'refill-status'), 'Supply available');
    });

    testWidgets('the call button has a name for screen readers', (t) async {
      await open(t, stock());
      expect(find.byTooltip('Call Pharmacy'), findsWidgets);
    });
  });

  group('Mark as Refilled', () {
    testWidgets('a known larger package is saved as a refill', (t) async {
      final src = await open(t, stock());
      await tapMark(t);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved, [
        {'newQuantity': 60, 'reason': 'refill'},
      ]);
    });

    testWidgets('when the package is not larger, the count is asked for', (
      t,
    ) async {
      final src = await open(t, stock(remaining: 40, package: 40, perDay: 0));
      await tapMark(t);
      await t.pumpAndSettle();
      // Nothing was "saved" with the same number; the sheet is open with the
      // refill reason already chosen.
      expect(src.saved, isEmpty);
      expect(find.byKey(const Key('adjust-count-field')), findsOneWidget);
      final chip = t.widget<ChoiceChip>(
        find.byKey(const Key('adjust-reason-refill')),
      );
      expect(chip.selected, isTrue);

      await t.enterText(find.byKey(const Key('adjust-count-field')), '100');
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved, [
        {'newQuantity': 100, 'reason': 'refill'},
      ]);
    });

    testWidgets('cancelling that sheet saves nothing', (t) async {
      final src = await open(t, stock(remaining: 40, package: 40, perDay: 0));
      await tapMark(t);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('adjust-cancel')));
      await t.pumpAndSettle();
      expect(src.saved, isEmpty);
    });

    testWidgets('a slow save says it is saved on this phone', (t) async {
      final src = FakeStock()..saveDelay = const Duration(seconds: 10);
      await open(t, stock(), source: src);
      await tapMark(t);
      await t.pump();
      await t.pump(const Duration(seconds: 4));
      expect(find.text(l10nOf(t).savedQueuedNotice), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: everything fits', (t) async {
          await open(
            t,
            stock(),
            locale: Locale(code),
            screen: Size(width, 900),
          );
          final l10n = l10nOf(t);
          expect(find.text(l10n.refillTitle), findsOneWidget);
          expect(find.text(l10n.refillStatusLow), findsOneWidget);
          expect(find.text(l10n.refillRunsOut), findsOneWidget);
          expect(find.text(l10n.refillMarkRefilled), findsOneWidget);
          expect(find.text(l10n.refillCallPharmacy), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, stock(), screen: const Size(320, 900));
      expect(t.takeException(), isNull);
    });
  });
}
