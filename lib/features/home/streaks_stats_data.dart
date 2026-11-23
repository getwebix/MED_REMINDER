import 'dart:math' as math;

import 'package:timezone/timezone.dart' as tz;

import '../../core/dose_engine.dart';
import '../../core/streak_calculator.dart';
import '../../models/dose.dart';

/// The numbers behind the Streaks & Stats screen. Everything here is worked
/// out from the profile's real doses; the words are chosen by the screen.
enum StreakTrendRange { thirtyDays, ninetyDays }

/// One day of the adherence trend.
class StreakTrendPoint {
  const StreakTrendPoint({required this.date, required this.percent});

  final DateTime date;
  final int percent;
}

/// What an achievement is for; the screen turns it into words and an icon.
enum StreakAchievementKind {
  streak3,
  streak7,
  streak14,
  streak30,
  perfectWeek,
  consistency,
  firstSteps,
}

extension StreakAchievementKindInfo on StreakAchievementKind {
  /// The number of days of a streak achievement (null for the others).
  int? get streakDays => switch (this) {
    StreakAchievementKind.streak3 => 3,
    StreakAchievementKind.streak7 => 7,
    StreakAchievementKind.streak14 => 14,
    StreakAchievementKind.streak30 => 30,
    _ => null,
  };

  bool get isStreak => streakDays != null;
}

class StreakStatsSummary {
  const StreakStatsSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.monthAdherencePercent,
    required this.goalDays,
    required this.achievements,
  });

  final int currentStreak;
  final int longestStreak;
  final int monthAdherencePercent;
  final int goalDays;
  final List<StreakAchievementKind> achievements;

  double get goalProgress {
    if (goalDays <= 0) return 0;
    return (currentStreak / goalDays).clamp(0.0, 1.0);
  }

  int get daysUntilGoal => math.max(0, goalDays - currentStreak);
}

class StreaksStatsData {
  StreaksStatsData._();

  /// The streak goal shown on the screen.
  static const int goalDays = 30;

  /// The adherence line the trend chart draws.
  static const int targetPercent = 80;

  static StreakStatsSummary summary({
    required StreakResult result,
    required int monthAdherencePercent,
  }) {
    return StreakStatsSummary(
      currentStreak: result.current,
      longestStreak: result.longest,
      monthAdherencePercent: monthAdherencePercent,
      goalDays: goalDays,
      achievements: achievements(
        currentStreak: result.current,
        longestStreak: result.longest,
        totalTaken: result.totalTaken,
      ),
    );
  }

  /// The achievements the person has earned (one streak tier, the perfect
  /// week, and one dose milestone).
  static List<StreakAchievementKind> achievements({
    required int currentStreak,
    required int longestStreak,
    required int totalTaken,
  }) {
    return [
      if (currentStreak >= 30)
        StreakAchievementKind.streak30
      else if (currentStreak >= 14)
        StreakAchievementKind.streak14
      else if (currentStreak >= 7)
        StreakAchievementKind.streak7
      else if (currentStreak >= 3)
        StreakAchievementKind.streak3,
      if (longestStreak >= 7) StreakAchievementKind.perfectWeek,
      if (totalTaken >= 30)
        StreakAchievementKind.consistency
      else if (totalTaken >= 1)
        StreakAchievementKind.firstSteps,
    ];
  }

  /// One point per calendar day of the range: the share of that day's
  /// scheduled doses that were taken. Days are in the profile's zone, like
  /// the streak on Home.
  static List<StreakTrendPoint> trend({
    required List<Dose> doses,
    required tz.Location? zone,
    required StreakTrendRange range,
    required DateTime now,
  }) {
    final rangeDays = range == StreakTrendRange.ninetyDays ? 90 : 30;
    final today = zone == null
        ? DateTime.utc(now.year, now.month, now.day)
        : DoseEngine.todayIn(zone, now: now);

    final buckets = <DateTime, _DayCount>{};
    for (final dose in doses) {
      if (dose.isPrn) continue;
      final day = StreakCalculator.dayIn(dose.scheduledAt, zone);
      final count = buckets.putIfAbsent(day, _DayCount.new);
      switch (dose.status) {
        case DoseStatus.taken:
          count.taken++;
        case DoseStatus.skipped:
          count.skipped++;
        case DoseStatus.missed:
          count.missed++;
        case DoseStatus.pending:
          if (dose.missDeadline.isBefore(now.toUtc())) count.missed++;
        case DoseStatus.snoozed:
          break;
      }
    }

    // Calendar arithmetic, so a daylight-saving day is not skipped or doubled.
    return [
      for (var i = 0; i < rangeDays; i++)
        _point(
          DateTime.utc(
            today.year,
            today.month,
            today.day - (rangeDays - 1) + i,
          ),
          buckets,
        ),
    ];
  }

  static StreakTrendPoint _point(
    DateTime day,
    Map<DateTime, _DayCount> buckets,
  ) {
    final count = buckets[day];
    final total = count?.total ?? 0;
    final percent = total == 0 ? 0 : ((count!.taken / total) * 100).round();
    return StreakTrendPoint(
      date: DateTime(day.year, day.month, day.day),
      percent: percent,
    );
  }
}

class _DayCount {
  int taken = 0;
  int missed = 0;
  int skipped = 0;

  int get total => taken + missed + skipped;
}
