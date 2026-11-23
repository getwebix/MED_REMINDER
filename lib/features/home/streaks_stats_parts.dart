import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'streaks_stats_chart.dart';
import 'streaks_stats_data.dart';

/// A white rounded card with the soft shadow of this screen.
class StreaksCard extends StatelessWidget {
  const StreaksCard({super.key, required this.padding, required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: AppColors.streakCardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The dark top bar: back, title, share, and the encouragement line.
class StreaksHeader extends StatelessWidget {
  const StreaksHeader({
    super.key,
    required this.userName,
    required this.currentStreak,
    required this.onShare,
    this.canShare = true,
  });

  /// The person's name (null or empty: the line is written without it).
  final String? userName;
  final int currentStreak;
  final VoidCallback onShare;

  /// False while there are no numbers to share yet.
  final bool canShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = userName?.trim() ?? '';
    final running = currentStreak > 0;
    final title = running
        ? (name.isEmpty
              ? l10n.streaksBannerKeepUpNoName
              : l10n.streaksBannerKeepUp(name))
        : (name.isEmpty
              ? l10n.streaksBannerStartNoName
              : l10n.streaksBannerStart(name));
    final body = running
        ? l10n.streaksBannerKeepUpBody
        : l10n.streaksBannerStartBody;

    return Container(
      width: double.infinity,
      color: AppColors.streakHeader,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 14),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.surface,
                      size: 24,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.streaksTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('streaks-share'),
                    tooltip: l10n.streaksShareTooltip,
                    onPressed: canShare ? onShare : null,
                    icon: Icon(
                      Icons.share_outlined,
                      color: canShare
                          ? AppColors.surface
                          : AppColors.surface.withValues(alpha: 0.4),
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.streakHeaderCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        key: const Key('streaks-banner-title'),
                        style: const TextStyle(
                          color: AppColors.surface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        style: const TextStyle(
                          color: AppColors.headerSubtext,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The big current streak with the progress towards the goal.
class CurrentStreakCard extends StatelessWidget {
  const CurrentStreakCard({super.key, required this.summary});

  final StreakStatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreaksCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.streakFireBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text('🔥', style: TextStyle(fontSize: 27)),
          ),
          const SizedBox(height: 9),
          Text(
            l10n.streaksCurrent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.streaksDaysCount(summary.currentStreak),
              key: const Key('streaks-current'),
              style: const TextStyle(
                color: AppColors.streakHeader,
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.streaksGoal(summary.goalDays),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                '0',
                style: TextStyle(color: AppColors.formSubtitle, fontSize: 10),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.progressTrackLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: summary.goalProgress,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.streakMint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '${summary.goalDays}',
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            summary.daysUntilGoal > 0
                ? l10n.streaksMoreToGoal(summary.daysUntilGoal)
                : l10n.streaksGoalReached,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.streakMint,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Best streak and this month's adherence, side by side.
class StreaksMiniStats extends StatelessWidget {
  const StreaksMiniStats({super.key, required this.summary});

  final StreakStatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasBest = summary.longestStreak > 0;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _MiniStatCard(
              icon: Icons.emoji_events_outlined,
              iconColor: AppColors.streakGold,
              iconBackground: AppColors.streakGoldBackground,
              label: l10n.streaksBest,
              value: l10n.streaksDaysCount(summary.longestStreak),
              valueKey: const Key('streaks-best'),
              footer: hasBest
                  ? l10n.streaksBestFooter
                  : l10n.streaksNoStreakYet,
              footerColor: hasBest
                  ? AppColors.streakGold
                  : AppColors.formSubtitle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _MiniStatCard(
              icon: Icons.calendar_today_outlined,
              iconColor: AppColors.streakMint,
              iconBackground: AppColors.streakMintBackground,
              label: l10n.streaksThisMonth,
              value: '${summary.monthAdherencePercent}%',
              valueKey: const Key('streaks-month'),
              footer: l10n.streaksAdherenceRate,
              footerColor: AppColors.formSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
    required this.valueKey,
    required this.footer,
    required this.footerColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;
  final Key valueKey;
  final String footer;
  final Color footerColor;

  @override
  Widget build(BuildContext context) {
    return StreaksCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 9),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              key: valueKey,
              style: const TextStyle(
                color: AppColors.streakHeader,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            footer,
            textAlign: TextAlign.center,
            style: TextStyle(color: footerColor, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// The adherence trend chart with its 30 / 90 day switch.
class StreaksTrendCard extends StatelessWidget {
  const StreaksTrendCard({
    super.key,
    required this.points,
    required this.range,
    required this.onRange,
  });

  final List<StreakTrendPoint> points;
  final StreakTrendRange range;
  final ValueChanged<StreakTrendRange> onRange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreaksCard(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.streaksTrendTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _RangeButton(
                key: const Key('streaks-range-30'),
                label: l10n.streaksRange30,
                selected: range == StreakTrendRange.thirtyDays,
                onTap: () => onRange(StreakTrendRange.thirtyDays),
              ),
              const SizedBox(width: 6),
              _RangeButton(
                key: const Key('streaks-range-90'),
                label: l10n.streaksRange90,
                selected: range == StreakTrendRange.ninetyDays,
                onTap: () => onRange(StreakTrendRange.ninetyDays),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 145,
            width: double.infinity,
            child: StreakTrendChart(points: points),
          ),
        ],
      ),
    );
  }
}

class _RangeButton extends StatelessWidget {
  const _RangeButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.streakMint
                  : AppColors.streakMintBackground,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.surface : AppColors.streakMint,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The achievements the person has earned.
class StreaksAchievementsCard extends StatelessWidget {
  const StreaksAchievementsCard({super.key, required this.achievements});

  final List<StreakAchievementKind> achievements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreaksCard(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.streaksAchievements,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          if (achievements.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  l10n.streaksAchievementsEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 12,
                  ),
                ),
              ),
            )
          else
            for (final kind in achievements) _AchievementRow(kind: kind),
        ],
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.kind});

  final StreakAchievementKind kind;

  (String, String) _words(AppLocalizations l10n) {
    return switch (kind) {
      StreakAchievementKind.streak3 => (
        l10n.streaksAchStreakTitle(3),
        l10n.streaksAchStreak3Sub,
      ),
      StreakAchievementKind.streak7 => (
        l10n.streaksAchStreakTitle(7),
        l10n.streaksAchStreak7Sub,
      ),
      StreakAchievementKind.streak14 => (
        l10n.streaksAchStreakTitle(14),
        l10n.streaksAchStreak14Sub,
      ),
      StreakAchievementKind.streak30 => (
        l10n.streaksAchStreakTitle(30),
        l10n.streaksAchStreak30Sub,
      ),
      StreakAchievementKind.perfectWeek => (
        l10n.streaksAchPerfectWeekTitle,
        l10n.streaksAchPerfectWeekSub,
      ),
      StreakAchievementKind.consistency => (
        l10n.streaksAchConsistencyTitle,
        l10n.streaksAchConsistencySub,
      ),
      StreakAchievementKind.firstSteps => (
        l10n.streaksAchFirstStepsTitle,
        l10n.streaksAchFirstStepsSub,
      ),
    };
  }

  IconData get _icon {
    if (kind.isStreak) return Icons.local_fire_department_rounded;
    return kind == StreakAchievementKind.perfectWeek
        ? Icons.star_outline_rounded
        : Icons.emoji_events_outlined;
  }

  Color get _color {
    if (kind.isStreak) return AppColors.streakGold;
    return kind == StreakAchievementKind.perfectWeek
        ? AppColors.streakHeader
        : AppColors.streakFire;
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _words(AppLocalizations.of(context));

    return Container(
      key: Key('streaks-achievement-${kind.name}'),
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.progressTrackLight)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.streakAchievementBackground,
              shape: BoxShape.circle,
              border: Border.all(color: _color.withValues(alpha: 0.35)),
            ),
            child: Icon(_icon, color: _color, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(_icon, color: _color, size: 17),
        ],
      ),
    );
  }
}
