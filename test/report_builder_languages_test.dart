import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reports/adherence_calculator.dart';
import 'package:med_remind_app/core/reports/report_builder_controller.dart';
import 'package:med_remind_app/core/reports/report_csv_builder.dart';
import 'package:med_remind_app/core/reports/report_data_source.dart';
import 'package:med_remind_app/core/reports/report_models.dart';
import 'package:med_remind_app/core/reports/report_options.dart';
import 'package:med_remind_app/features/reports/report_preview_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

ReportBuilderController make({Object? failLoad}) {
  return ReportBuilderController(
    loadData: (r, o) async {
      if (failLoad != null) throw failLoad;
      final doses = [
        for (var i = 0; i < 3; i++)
          ReportDose(
            id: 't$i',
            medicationId: 'm',
            medName: 'Metformin',
            scheduledAt: r.from,
            status: ReportDoseStatus.taken,
          ),
        ReportDose(
          id: 'x',
          medicationId: 'm',
          medName: 'Metformin',
          scheduledAt: r.from,
          status: ReportDoseStatus.missed,
        ),
      ];
      return ReportData(
        range: r,
        generatedAt: DateTime.now(),
        options: o,
        adherence: AdherenceCalculator.summarize(doses, r),
        unavailable: const {ReportSection.vitals},
      );
    },
    buildFiles: (d) async => ReportFiles(
      pdf: Uint8List(2048),
      csv: ReportCsv(fileName: 'a.csv', text: '', bytes: Uint8List(512)),
    ),
  );
}

Future<void> open(
  WidgetTester t,
  ReportBuilderController c,
  String language,
  Size size,
) async {
  t.view.physicalSize = Size(size.width * 2, size.height * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ReportPreviewScreen(controller: c, proCheck: () async => true),
    ),
  );
  await t.pump();
}

Future<void> generate(WidgetTester t) async {
  final button = find.byType(ElevatedButton).last;
  await t.ensureVisible(button);
  await t.pump();
  await t.tap(button);
  await t.pump();
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

const english = [
  'Build Report',
  'DATE RANGE',
  'Last 7 days',
  'Last 30 days',
  'Generate Report',
  'Report ready',
  'Share PDF',
  'Share CSV',
  'Preview PDF',
  'Try again',
];

void main() {
  for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(768, 1024),
    ]) {
      final name = '$code ${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('$name: form, then the finished report', (t) async {
        await open(t, make(), code, size);
        expect(t.takeException(), isNull);
        await generate(t);
        expect(find.byKey(const Key('report-percent')), findsOneWidget);
        expect(t.takeException(), isNull);
        if (code != 'en') {
          for (final text in english) {
            expect(find.text(text), findsNothing, reason: text);
          }
        }
      });

      testWidgets('$name: the error message', (t) async {
        await open(t, make(failLoad: Exception('offline')), code, size);
        await generate(t);
        expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
        expect(t.takeException(), isNull);
        if (code != 'en') {
          expect(find.text('Try again'), findsNothing);
        }
      });
    }
  }
}
