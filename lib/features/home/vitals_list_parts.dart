import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import 'vitals_data.dart';
import 'vitals_words.dart';

BoxDecoration _box({double radius = 12, bool shadow = false}) {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.outline),
    boxShadow: shadow
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ]
        : null,
  );
}

/// The dark top bar: back, title, the profile picture.
class VitalsListHeader extends StatelessWidget {
  const VitalsListHeader({super.key, this.profileImagePath});

  final String? profileImagePath;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 66,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.surface,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    l10n.vitalsListTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AppAvatar(
                  size: 38,
                  imagePath: profileImagePath,
                  ringColor: AppColors.surface,
                  ringWidth: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "PROFILE: name".
class VitalsProfileRow extends StatelessWidget {
  const VitalsProfileRow({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${l10n.vitalsListProfile.toUpperCase()}: ',
          style: TextStyle(
            color: AppColors.formAccent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: VitalsWords.spacing(context, 0.4),
          ),
        ),
        Flexible(
          child: Text(
            name,
            key: const Key('vitals-profile-name'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// How many vitals are tracked, when the last was logged, and the + button.
class VitalsSummaryCard extends StatelessWidget {
  const VitalsSummaryCard({
    super.key,
    required this.metrics,
    required this.onAdd,
  });

  final List<VitalMetric> metrics;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final latest = VitalsData.latestUpdate(metrics);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
      decoration: _box(shadow: true),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vitalsListTracked(metrics.length),
                  key: const Key('vitals-tracked'),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.formAccent,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        latest == null
                            ? l10n.vitalsListNoneLogged
                            : l10n.vitalsListLastUpdated(
                                VitalsWords.inSentence(context, latest),
                              ),
                        key: const Key('vitals-last-updated'),
                        style: const TextStyle(
                          color: AppColors.formSubtitle,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: l10n.vitalsAddTitle,
            excludeSemantics: true,
            child: Material(
              color: AppColors.formAccent,
              shape: const CircleBorder(),
              child: InkWell(
                key: const Key('vitals-add'),
                onTap: onAdd,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.surface,
                    size: 29,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Import from Health Connect / Apple Health.
class VitalsHealthSyncCard extends StatelessWidget {
  const VitalsHealthSyncCard({
    super.key,
    required this.appName,
    required this.lastSync,
    required this.syncing,
    required this.onSync,
  });

  final String appName;
  final DateTime? lastSync;
  final bool syncing;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = lastSync;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: _box(),
      child: Row(
        children: [
          const Icon(Icons.sync_rounded, color: AppColors.formAccent, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthSyncTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.healthSyncSubtitle(appName),
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  last == null
                      ? l10n.healthSyncNever
                      : l10n.healthSyncLast(
                          VitalsWords.inSentence(context, last),
                        ),
                  key: const Key('vitals-sync-last'),
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          syncing
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.formAccent,
                  ),
                )
              : FilledButton(
                  key: const Key('vitals-sync'),
                  onPressed: onSync,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.formAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: Text(l10n.healthSyncButton),
                ),
        ],
      ),
    );
  }
}

/// A plain card with a message (and Try Again).
class VitalsInfoCard extends StatelessWidget {
  const VitalsInfoCard({
    super.key,
    required this.text,
    this.onRetry,
    this.messageKey,
  });

  final String text;
  final VoidCallback? onRetry;
  final Key? messageKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: Column(
        children: [
          Text(
            text,
            key: messageKey,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            TextButton(
              key: const Key('vitals-retry'),
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).vitalsRetry),
            ),
          ],
        ],
      ),
    );
  }
}

/// "1 of 4 metrics logged today".
class VitalsLoggedTodayBar extends StatelessWidget {
  const VitalsLoggedTodayBar({super.key, required this.metrics});

  final List<VitalMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 43),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: AppColors.formAccent,
            size: 17,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.vitalsLoggedToday(
                VitalsData.loggedToday(metrics),
                metrics.length,
              ),
              key: const Key('vitals-logged-today'),
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of advice at the bottom (not a button).
class VitalsHintBar extends StatelessWidget {
  const VitalsHintBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.successBackground,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.query_stats_rounded,
              color: AppColors.formAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              l10n.vitalsListHint,
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One vital: name, when, the newest value with its trend arrow, the sub-line
/// and a small line of the recent values.
class VitalMetricCard extends StatelessWidget {
  const VitalMetricCard({super.key, required this.metric, required this.onTap});

  final VitalMetric metric;
  final VoidCallback onTap;

  Color get _trendColor => metric.trend == VitalTrend.up
      ? AppColors.hintAccent
      : AppColors.formAccent;

  Color get _iconColor =>
      metric.type == VitalType.weight ? AppColors.formAccent : AppColors.error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final glucose = metric.type == VitalType.bloodGlucose;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('vitals-card-${metric.type.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 118),
          padding: const EdgeInsets.fromLTRB(13, 13, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(metric.icon, color: _iconColor, size: 24),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          VitalsWords.name(l10n, metric.type),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          VitalsWords.line(context, metric.recordedAt),
                          style: const TextStyle(
                            color: AppColors.formAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            metric.value,
                            key: Key('vitals-value-${metric.type.name}'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(metric.trendIcon, size: 16, color: _trendColor),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        metric.unit,
                        style: const TextStyle(
                          color: AppColors.formAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      VitalsWords.detail(l10n, metric),
                      style: TextStyle(
                        color: glucose
                            ? AppColors.success
                            : AppColors.formSubtitle,
                        fontSize: 11,
                        fontWeight: glucose ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 70,
                    height: 25,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: CustomPaint(
                        painter: _SparklinePainter(
                          values: metric.history,
                          color: AppColors.formAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small line of recent values (oldest on the left).
class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(maxValue - minValue, 1.0);

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final normalized = (values[i] - minValue) / range;
      final y = size.height - (normalized * (size.height - 5)) - 2.5;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) {
    return old.values != values || old.color != color;
  }
}
