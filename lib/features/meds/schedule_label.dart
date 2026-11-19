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
