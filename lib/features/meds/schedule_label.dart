import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/app_localizations.dart';
import '../../models/schedule.dart';

/// The short "how often" text on a medicine card, in the person's language.
/// (Schedule.description is English only and is not shown to people.)
class ScheduleLabel {
  const ScheduleLabel._();

  static String of(AppLocalizations l10n, Schedule schedule) {
    switch (schedule.type) {
      case ScheduleType.prn:
        return l10n.medsFrequencyAsNeeded;
      case ScheduleType.taper:
        return l10n.medsFrequencyTapering;
      case ScheduleType.cyclical:
        return schedule.times.isEmpty
            ? l10n.medsScheduleNotSet
            : l10n.medsFrequencyCyclical(schedule.times.length);
      case ScheduleType.weekdays:
        return schedule.times.isEmpty
            ? l10n.medsScheduleNotSet
            : l10n.medsFrequencySelectedDays(schedule.times.length);
      case ScheduleType.daily:
        return schedule.times.isEmpty
            ? l10n.medsScheduleNotSet
            : l10n.medsFrequencyDaily(schedule.times.length);
    }
  }
}

/// The words and formats of the schedule screens, in the person's language.
class ScheduleWords {
  const ScheduleWords._();

  static String typeLabel(AppLocalizations l10n, ScheduleType type) {
    return switch (type) {
      ScheduleType.daily => l10n.schedTypeDaily,
      ScheduleType.weekdays => l10n.schedTypeWeekdays,
      ScheduleType.cyclical => l10n.schedTypeCyclical,
      ScheduleType.prn => l10n.schedTypePrn,
      ScheduleType.taper => l10n.schedTypeTaper,
    };
  }

  static String typeDescription(AppLocalizations l10n, ScheduleType type) {
    return switch (type) {
      ScheduleType.daily => l10n.schedDescDaily,
      ScheduleType.weekdays => l10n.schedDescWeekdays,
      ScheduleType.cyclical => l10n.schedDescCyclical,
      ScheduleType.prn => l10n.schedDescPrn,
      ScheduleType.taper => l10n.schedDescTaper,
    };
  }

  static String mealLabel(AppLocalizations l10n, MealRelation relation) {
    return switch (relation) {
      MealRelation.beforeMeal => l10n.schedMealBefore,
      MealRelation.afterMeal => l10n.schedMealAfter,
      MealRelation.withMeal => l10n.schedMealWith,
      MealRelation.noRelation => l10n.schedMealNone,
    };
  }

  static String problemText(AppLocalizations l10n, ScheduleProblem problem) {
    return switch (problem) {
      ScheduleProblem.noTime => l10n.schedErrNeedTime,
      ScheduleProblem.noWeekday => l10n.schedErrNeedDay,
      ScheduleProblem.cycleIncomplete => l10n.schedErrNeedCycle,
      ScheduleProblem.cycleNotPositive => l10n.schedErrCycleNotPositive,
      ScheduleProblem.noTaperStep => l10n.schedErrNeedStep,
      ScheduleProblem.taperStepDays => l10n.schedErrStepDays,
      ScheduleProblem.taperStepDose => l10n.schedErrStepDose,
      ScheduleProblem.taperStepTime => l10n.schedErrStepTime,
      ScheduleProblem.endBeforeStart => l10n.schedErrEndBeforeStart,
      ScheduleProblem.badTime ||
      ScheduleProblem.badWeekday => l10n.schedErrInvalid,
    };
  }

  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).toString();

  /// "08:00" (as stored) -> "8:00 AM" or "08:00", as the phone's language and
  /// the app language show times.
  static String time(BuildContext context, String hhmm) {
    final parts = hhmm.split(':');
    final hour = int.tryParse(parts.first) ?? 0;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateFormat.jm(_locale(context))
        .format(DateTime(2000, 1, 1, hour, minute));
  }

  /// A weekday (1 = Monday ... 7 = Sunday) in short form.
  static String weekday(BuildContext context, int day) {
    // 1 January 2024 was a Monday.
    return DateFormat.E(_locale(context)).format(DateTime(2024, 1, day));
  }

  /// The weekday of an instant, as the phone shows it.
  static String weekdayOf(BuildContext context, DateTime at) {
    return DateFormat.E(_locale(context)).format(at.toLocal());
  }

  static String date(BuildContext context, DateTime value) {
    return DateFormat.yMMMd(_locale(context)).format(value);
  }

  /// A short line about a schedule: the days (or the cycle, or the number of
  /// steps) and the times, in the person's language.
  static String summary(
    BuildContext context,
    AppLocalizations l10n,
    Schedule schedule,
  ) {
    final times = [
      for (final time in schedule.times) ScheduleWords.time(context, time),
    ].join(', ');

    switch (schedule.type) {
      case ScheduleType.daily:
        return times;
      case ScheduleType.weekdays:
        final days = [
          for (final day in schedule.weekdays) weekday(context, day),
        ].join(', ');
        return times.isEmpty ? days : '$days · $times';
      case ScheduleType.cyclical:
        final cycle = l10n.schedSumCycle(
          schedule.cycleOn ?? 0,
          schedule.cycleOff ?? 0,
        );
        return times.isEmpty ? cycle : '$cycle · $times';
      case ScheduleType.prn:
        return l10n.schedDescPrn;
      case ScheduleType.taper:
        return l10n.schedSumTaper(schedule.taperSteps.length);
    }
  }
}
