import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reports/report_csv_builder.dart';
import 'package:med_remind_app/core/reports/report_csv_labels.dart';
import 'package:med_remind_app/core/reports/report_l10n.dart';
import 'package:med_remind_app/core/reports/report_pdf_builder.dart';
import 'package:med_remind_app/core/reports/report_pdf_labels.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

import 'report_pdf_builder_test.dart' show sample, loadFonts;

/// Every word of the CSV labels, by name, to compare with the English ones.
Map<String, String> csvWords(ReportCsvLabels l) => {
  'title': l.title,
  'profile': l.profile,
  'dateRange': l.dateRange,
  'generatedAt': l.generatedAt,
  'disclaimerLabel': l.disclaimerLabel,
  'disclaimer': l.disclaimer,
  'adherenceSummary': l.adherenceSummary,
  'adherenceByDay': l.adherenceByDay,
  'adherenceByMedication': l.adherenceByMedication,
  'missedReasons': l.missedReasons,
  'vitals': l.vitals,
  'sideEffects': l.sideEffects,
  'date': l.date,
  'dateTime': l.dateTime,
  'medication': l.medication,
  'taken': l.taken,
  'missed': l.missed,
  'skipped': l.skipped,
  'pending': l.pending,
  'adherencePercent': l.adherencePercent,
  'reason': l.reason,
  'count': l.count,
  'type': l.type,
  'readings': l.readings,
  'average': l.average,
  'min': l.min,
  'max': l.max,
  'unit': l.unit,
  'symptom': l.symptom,
  'severity': l.severity,
  'notes': l.notes,
  'reasonForgot': l.reasonForgot,
  'reasonSideEffect': l.reasonSideEffect,
  'reasonRanOut': l.reasonRanOut,
  'reasonOther': l.reasonOther,
  'reasonUnspecified': l.reasonUnspecified,
  'vitalBloodPressure': l.vitalBloodPressure,
  'vitalGlucose': l.vitalGlucose,
  'vitalWeight': l.vitalWeight,
  'vitalHeartRate': l.vitalHeartRate,
  'noData': l.noData,
  'notAvailable': l.notAvailable,
  'truncatedNote': l.truncatedNote,
};

Map<String, String> pdfWords(ReportPdfLabels l) => {
  'subtitle': l.subtitle,
  'overallAdherence': l.overallAdherence,
  'decidedDoses': l.decidedDoses,
  'dayOverview': l.dayOverview,
  'legendAllTaken': l.legendAllTaken,
  'legendMissed': l.legendMissed,
  'legendSkipped': l.legendSkipped,
  'legendPending': l.legendPending,
  'legendNoDoses': l.legendNoDoses,
  'page': l.page,
};

/// Words that are spelled the same in English and in the other language
/// (French shares these Latin words).
const sameOnPurpose = {
  'fr': {'type', 'date', 'min', 'max', 'notes'},
  'es': <String>{},
  'hi': <String>{},
  'ar': <String>{},
};

void main() {
  const others = ['es', 'fr', 'ar', 'hi'];
  final en = lookupAppLocalizations(const Locale('en'));
  final enCsv = csvWords(ReportL10n.csv(en));
  final enPdf = pdfWords(ReportL10n.pdf(en));

  group('the report words come from the app language', () {
    for (final code in ['en', ...others]) {
      final l10n = lookupAppLocalizations(Locale(code));

      test('$code: no word is empty and the page label has both numbers', () {
        for (final e in [
          ...csvWords(ReportL10n.csv(l10n)).entries,
          ...pdfWords(ReportL10n.pdf(l10n)).entries,
        ]) {
          expect(e.value.trim(), isNotEmpty, reason: e.key);
        }
        final page = ReportL10n.pdf(l10n).pageLabel(3, 9);
        expect(page, contains('3'));
        expect(page, contains('9'));
        expect(page, isNot(contains('{')));
      });

      if (code == 'en') continue;

      test('$code: every word is translated (none left in English)', () {
        final skip = sameOnPurpose[code]!;
        final csv = csvWords(ReportL10n.csv(l10n));
        final pdf = pdfWords(ReportL10n.pdf(l10n));
        for (final e in csv.entries) {
          if (skip.contains(e.key)) continue;
          expect(e.value, isNot(enCsv[e.key]), reason: 'csv ${e.key}');
        }
        for (final e in pdf.entries) {
          if (skip.contains(e.key)) continue;
          expect(e.value, isNot(enPdf[e.key]), reason: 'pdf ${e.key}');
        }
      });
    }
  });

  group('files in every language', () {
    final fonts = loadFonts();
    const names = {
      'en': ('Sarah Johnson', 'Metformin'),
      'es': ('María Pérez', 'Metformina'),
      'fr': ('Hélène Dupont', 'Métformine'),
      'ar': ('سارة أحمد', 'ميتفورمين'),
      'hi': ('सारा जॉनसन', 'मेटफॉर्मिन'),
    };

    for (final code in ['en', ...others]) {
      test('$code: PDF and CSV are made, with no missing letters', () async {
        final l10n = lookupAppLocalizations(Locale(code));
        final (name, med) = names[code]!;
        final data = sample(
          14,
          name: name,
          medName: med,
          symptomText: med,
          notes: name,
        );
        final csvLabels = ReportL10n.csv(l10n);

        // The pdf package prints a warning when a letter has no glyph in any
        // of the fonts; collect them.
        final warnings = <String>[];
        late Uint8List pdf;
        await runZoned(
          () async {
            pdf = await ReportPdfBuilder.build(
              data,
              fonts: fonts,
              labels: csvLabels,
              pdfLabels: ReportL10n.pdf(l10n),
              rtl: code == 'ar',
            );
          },
          zoneSpecification: ZoneSpecification(
            print: (self, parent, zone, line) => warnings.add(line),
          ),
        );

        expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
        expect(
          warnings.where((w) => w.contains('Unable to find')),
          isEmpty,
          reason: warnings.join('\n'),
        );

        final csv = ReportCsvBuilder.build(data, labels: csvLabels);
        expect(csv.text, contains(csvLabels.title));
        expect(csv.text, contains(name));
        expect(csv.text, contains(med));
        expect(csv.text, contains(csvLabels.disclaimer));
      });
    }
  });
}
