import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/app_localizations.dart';
import 'vitals_chart_data.dart';
import 'vitals_data.dart';

/// Words and dates shared by the Vitals screens (list, chart, log).
class VitalsWords {
  VitalsWords._();

  /// "Blood Pressure", "Blood Glucose", "Weight", "Heart Rate".
  static String name(AppLocalizations l10n, VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => l10n.vitalsNameBp,
      VitalType.bloodGlucose => l10n.vitalsNameGlucose,
      VitalType.weight => l10n.vitalsNameWeight,
      VitalType.heartRate => l10n.vitalsNameHr,
    };
  }

  static String status(AppLocalizations l10n, VitalChartStatus status) {
    return switch (status) {
      VitalChartStatus.normal => l10n.vitalsChartStatusNormal,
      VitalChartStatus.elevated => l10n.vitalsChartStatusElevated,
      VitalChartStatus.review => l10n.vitalsChartStatusReview,
      VitalChartStatus.recorded => l10n.vitalsChartStatusRecorded,
    };
  }

  /// The sub-line of a list card.
  static String detail(AppLocalizations l10n, VitalMetric metric) {
    return switch (metric.detail) {
      VitalDetailLine.target => l10n.vitalsDetailBp,
      VitalDetailLine.reference => l10n.vitalsDetailGlucose,
      VitalDetailLine.resting => l10n.vitalsDetailHr,
      VitalDetailLine.firstReading => l10n.vitalsDetailFirst,
      VitalDetailLine.noChange => l10n.vitalsDetailNoChange,
      VitalDetailLine.weightChange => l10n.vitalsDetailChange(
        metric.changeText ?? '',
      ),
    };
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int _daysAgo(DateTime date, DateTime now) {
    return DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
  }

  /// "Today, 7:47 PM" / "Yesterday, 9:30 PM" / "Nov 21, 2026, 8:00 AM" (a line
  /// of its own).
  static String line(BuildContext context, DateTime date, {DateTime? now}) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(locale).format(date);
    final days = _daysAgo(date, now ?? DateTime.now());
    if (days == 0) return l10n.vitalsChartToday(time);
    if (days == 1) return l10n.vitalsCardYesterday(time);
    return DateFormat.yMMMd(locale).add_jm().format(date);
  }

  /// "today, 7:47 PM" / "yesterday, 9:30 PM" / "Nov 21" (inside a sentence).
  static String inSentence(
    BuildContext context,
    DateTime date, {
    DateTime? now,
  }) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(locale).format(date);
    final days = _daysAgo(date, now ?? DateTime.now());
    if (days == 0) return l10n.vitalsWhenToday(time);
    if (days == 1) return l10n.vitalsWhenYesterday(time);
    return DateFormat.MMMd(locale).format(date);
  }

  /// Whether [date] is today.
  static bool isToday(DateTime date, {DateTime? now}) =>
      _sameDay(date, now ?? DateTime.now());

  /// Letter spacing for small capital headings: none in scripts that join or
  /// have no capitals (Arabic, Hindi), where spacing breaks the letters apart.
  static double spacing(BuildContext context, double value) {
    final code = Localizations.localeOf(context).languageCode;
    return (code == 'ar' || code == 'hi') ? 0 : value;
  }
}
