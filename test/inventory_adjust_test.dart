import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/medicine_type.dart';
import 'package:med_remind_app/features/meds/inventory_data.dart';
import 'package:med_remind_app/features/meds/inventory_screen.dart';
import 'package:med_remind_app/features/meds/inventory_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

InventoryItem stock(
  String id,
  String name, {
  int remaining = 20,
  int package = 60,
  double perDay = 2,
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
    unitLabel: 'tablet',
    countKnown: known,
  );
}

class FakeStock implements InventorySource {
  FakeStock(this.items);

  List<InventoryItem> items;
  Object? saveError;
  Duration saveDelay = Duration.zero;
  final saved = <Map<String, Object?>>[];
  final controller = StreamController<List<InventoryItem>>.broadcast();

  @override
  Stream<List<InventoryItem>> watch(String profileId) async* {
    yield items;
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
    if (saveError != null) throw saveError!;
    saved.add({
      'from': item.remainingQuantity,
      'newQuantity': newQuantity,
      'reason': reason,
    });
  }
}

Future<FakeStock> open(
  WidgetTester t,
  List<InventoryItem> items, {
  Locale locale = const Locale('en'),
  Size screen = const Size(390, 844),
  FakeStock? source,
}) async {
  t.view.physicalSize = screen * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final fake = source ?? FakeStock(items);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: InventoryScreen(key: UniqueKey(), source: fake, profileId: 'p'),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return fake;
}

Future<void> openSheet(WidgetTester t, String text) async {
  await t.tap(find.textContaining(text).first);
  await t.pumpAndSettle();
}

void main() {
  group('Adjust count', () {
    testWidgets('typing a number and saving sends it with the reason', (
      t,
    ) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      await t.enterText(find.byKey(const Key('adjust-count-field')), '45');
      await t.tap(find.byKey(const Key('adjust-reason-lost')));
      await t.pump();
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved, [
        {'from': 20, 'newQuantity': 45, 'reason': 'lost_or_damaged'},
      ]);
      expect(find.text('Metformin count updated to 45'), findsOneWidget);
    });

    testWidgets('minus and plus change the number', (t) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      await t.tap(find.byKey(const Key('adjust-plus')));
      await t.tap(find.byKey(const Key('adjust-plus')));
      await t.tap(find.byKey(const Key('adjust-minus')));
      await t.pump();
      expect(
        t
            .widget<TextField>(find.byKey(const Key('adjust-count-field')))
            .controller!
            .text,
        '21',
      );
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved.single['newQuantity'], 21);
      expect(src.saved.single['reason'], 'manual_adjustment');
    });

    testWidgets('After refill picks the package count and the refill reason', (
      t,
    ) async {
      final src = await open(t, [stock('m1', 'Metformin', remaining: 3)]);
      await openSheet(t, 'Metformin');
      await t.tap(find.byKey(const Key('adjust-quick-refill')));
      await t.pump();
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved, [
        {'from': 3, 'newQuantity': 60, 'reason': 'refill'},
      ]);
    });

    testWidgets('only digits, and never above the allowed most', (t) async {
      await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      final field = find.byKey(const Key('adjust-count-field'));
      await t.enterText(field, '12ab');
      expect(t.widget<TextField>(field).controller!.text, '12');
      await t.enterText(field, '100000');
      expect(t.widget<TextField>(field).controller!.text, '100000');
      await t.enterText(field, '999999');
      expect(
        int.parse(t.widget<TextField>(field).controller!.text) <= 100000,
        isTrue,
      );
    });

    testWidgets('an empty field cannot be saved', (t) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      await t.enterText(find.byKey(const Key('adjust-count-field')), '');
      await t.pump();
      expect(
        t.widget<FilledButton>(find.byKey(const Key('adjust-save'))).onPressed,
        isNull,
      );
      expect(src.saved, isEmpty);
    });

    testWidgets('the same count saves nothing', (t) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pumpAndSettle();
      expect(src.saved, isEmpty);
    });

    testWidgets('cancel saves nothing', (t) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      await t.tap(find.byKey(const Key('adjust-cancel')));
      await t.pumpAndSettle();
      expect(src.saved, isEmpty);
    });

    testWidgets('a count that was never set starts empty, not at 0', (t) async {
      final src = await open(t, [
        stock('m1', 'Metformin', remaining: 0, known: false),
      ]);
      await t.tap(find.byKey(const Key('inventory-set-count')));
      await t.pumpAndSettle();
      expect(
        t
            .widget<TextField>(find.byKey(const Key('adjust-count-field')))
            .controller!
            .text,
        '',
      );
      expect(find.textContaining('Current on hand'), findsNothing);
      await t.enterText(find.byKey(const Key('adjust-count-field')), '30');
      await t.pump();
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved.single['newQuantity'], 30);
    });

    testWidgets('works from the latest count when it changed meanwhile', (
      t,
    ) async {
      final src = await open(t, [stock('m1', 'Metformin')]);
      await openSheet(t, 'Metformin');
      // A dose is taken while the sheet is open: 20 -> 19.
      src.items = [stock('m1', 'Metformin', remaining: 19)];
      src.controller.add(src.items);
      await t.pump();
      await t.enterText(find.byKey(const Key('adjust-count-field')), '50');
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(src.saved.single['from'], 19);
      expect(src.saved.single['newQuantity'], 50);
    });

    testWidgets('a slow save says it is saved on this phone', (t) async {
      final src = FakeStock([stock('m1', 'Metformin')])
        ..saveDelay = const Duration(seconds: 10);
      await open(t, const [], source: src);
      await openSheet(t, 'Metformin');
      await t.enterText(find.byKey(const Key('adjust-count-field')), '45');
      await t.tap(find.byKey(const Key('adjust-save')));
      await t.pump();
      await t.pump(const Duration(seconds: 4));
      expect(find.textContaining('count updated'), findsNothing);
      expect(find.text(l10nOf(t).savedQueuedNotice), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
    });
  });

  group('What the list claims', () {
    testWidgets('OK filter leaves out stock that was never counted', (t) async {
      await open(t, [
        stock('m1', 'Metformin'),
        stock('m2', 'Aspirin', remaining: 0, known: false),
      ]);
      await t.tap(find.text('OK').first);
      await t.pump();
      expect(find.textContaining('Metformin'), findsOneWidget);
      expect(find.textContaining('Aspirin'), findsNothing);
    });

    testWidgets('no daily use: says days cannot be worked out, no promise', (
      t,
    ) async {
      await open(t, [stock('m1', 'Metformin', perDay: 0, remaining: 40)]);
      final l10n = l10nOf(t);
      expect(find.text(l10n.inventoryNoEstimate), findsOneWidget);
      expect(find.text(l10n.inventorySufficient), findsNothing);
    });

    testWidgets('ok stock with a known use says how many days it covers', (
      t,
    ) async {
      await open(t, [stock('m1', 'Metformin', remaining: 40, perDay: 4)]);
      expect(find.textContaining('Enough for'), findsOneWidget);
    });

    testWidgets('long supply says sufficient supply', (t) async {
      await open(t, [stock('m1', 'Metformin', remaining: 60, perDay: 1)]);
      expect(find.text('Sufficient supply'), findsOneWidget);
    });
  });

  group('Languages and sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final width in [320.0, 390.0, 768.0]) {
        testWidgets('$code at $width: list and sheet fit', (t) async {
          await open(
            t,
            [
              stock('m1', 'Metformin hydrochloride extended release long name'),
              stock('m2', 'Aspirin', remaining: 2),
              stock('m3', 'Zinc', remaining: 0, known: false),
            ],
            locale: Locale(code),
            screen: Size(width, 900),
          );
          expect(t.takeException(), isNull);
          await t.tap(find.textContaining('Aspirin').first);
          await t.pumpAndSettle();
          final l10n = l10nOf(t);
          expect(find.text(l10n.inventoryReasonLabel), findsOneWidget);
          expect(find.text(l10n.inventoryReasonRefill), findsOneWidget);
          expect(find.text(l10n.inventoryReasonCorrection), findsOneWidget);
          expect(find.text(l10n.inventoryReasonLost), findsOneWidget);
          expect(find.text(l10n.inventoryAdjustSave), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('large text fits at 320', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, [
        stock('m1', 'Aspirin', remaining: 2),
      ], screen: const Size(320, 900));
      await t.tap(find.textContaining('Aspirin').first);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });
}

AppLocalizations l10nOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(InventoryScreen)));
