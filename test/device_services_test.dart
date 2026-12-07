import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/services/health_sync_service.dart';
import 'package:med_remind_app/core/vitals/health_sync_mapper.dart';
import 'package:med_remind_app/core/vitals/vital_types.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/profile_photo_picker.dart';

class Source implements HealthDataSource {
  @override
  VitalSource get source => VitalSource.healthConnect;

  @override
  Future<HealthAccess> ensureAccess() async => HealthAccess.granted;

  @override
  Future<List<RawHealthSample>> read(DateTime from, DateTime to) async => [
    RawHealthSample(
      kind: HealthSampleKind.weight,
      value: 70,
      from: to,
      uuid: 'u1',
    ),
  ];
}

class Store implements HealthSyncStateStore {
  DateTime? saved;

  @override
  Future<DateTime?> lastSync(String memberId) async => saved;

  @override
  Future<void> saveLastSync(String memberId, DateTime at) async => saved = at;
}

void main() {
  test('a save that never answers ends as failed, to be retried', () async {
    final store = Store();
    final service = HealthSyncService(
      source: Source(),
      store: store,
      isPro: () async => true,
      importer: (id, r) => Completer<Never>().future,
      limit: const Duration(milliseconds: 20),
    );
    expect((await service.syncNow('p1')).outcome, HealthSyncOutcome.failed);
    expect(store.saved, isNull);
    // Not left "running".
    expect((await service.syncNow('p1')).outcome, HealthSyncOutcome.failed);
  });

  for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (768.0, 1.0),
      (320.0, 2.0),
    ]) {
      testWidgets('photo sheet $code $width x$scale: no overflow', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 600);
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showProfilePhotoPicker(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        if (code != 'en') expect(find.text('Profile photo'), findsNothing);
      });
    }
  }
}
