import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import 'vitals_chart_data.dart';
import 'vitals_chart_painter.dart';
import 'vitals_data.dart';

/// The words of the Vitals Chart, in the app language.
class VitalsChartWords {
  VitalsChartWords._();

  static String title(AppLocalizations l10n, VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => l10n.vitalsChartTitleBp,
      VitalType.bloodGlucose => l10n.vitalsChartTitleGlucose,
      VitalType.weight => l10n.vitalsChartTitleWeight,
      VitalType.heartRate => l10n.vitalsChartTitleHr,
    };
  }

  static String series(AppLocalizations l10n, VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => l10n.vitalsChartSeriesBp,
      VitalType.bloodGlucose => l10n.vitalsChartSeriesGlucose,
      VitalType.weight => l10n.vitalsChartSeriesWeight,
      VitalType.heartRate => l10n.vitalsChartSeriesHr,
    };
  }

  static String metric(AppLocalizations l10n, VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => l10n.vitalsChartMetricBp,
      VitalType.bloodGlucose => l10n.vitalsChartMetricGlucose,
      VitalType.weight => l10n.vitalsChartMetricWeight,
      VitalType.heartRate => l10n.vitalsChartMetricHr,
    };
  }

  static String? reference(AppLocalizations l10n, VitalType type) {
    return switch (type) {
      VitalType.bloodPressure => l10n.vitalsChartRefBp,
      VitalType.bloodGlucose => l10n.vitalsChartRefGlucose,
      VitalType.heartRate => l10n.vitalsChartRefHr,
      VitalType.weight => null,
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

  static String trendSummary(
    AppLocalizations l10n,
    VitalType type,
    List<VitalChartReading> readings,
    VitalChartRange range,
  ) {
    final days = VitalsChartData.daysFor(range);
    return switch (VitalsChartData.trendKind(type, readings)) {
      VitalTrendKind.notEnough => l10n.vitalsChartTrendNotEnough,
      VitalTrendKind.stable => l10n.vitalsChartTrendStable(days),
      VitalTrendKind.up => l10n.vitalsChartTrendUp(metric(l10n, type), days),
      VitalTrendKind.down => l10n.vitalsChartTrendDown(
        metric(l10n, type),
        days,
      ),
    };
  }

  static String trendDetail(
    AppLocalizations l10n,
    VitalType type,
    List<VitalChartReading> readings,
  ) {
    return switch (VitalsChartData.detailKind(type, readings)) {
      VitalDetailKind.notEnough => l10n.vitalsChartTrendNotEnoughDetail,
      VitalDetailKind.inRange => l10n.vitalsChartDetailInRange,
      VitalDetailKind.outOfRange => l10n.vitalsChartDetailOutRange,
      VitalDetailKind.noRange => l10n.vitalsChartDetailNoRange,
    };
  }
}

BoxDecoration _cardDecoration({
  Color color = AppColors.surface,
  double r = 11,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(r),
    border: color == AppColors.surface
        ? Border.all(color: AppColors.outline)
        : null,
  );
}

/// The dark top bar: back, the vital's trend title, the profile picture.
class VitalsChartHeader extends StatelessWidget {
  const VitalsChartHeader({super.key, required this.type});

  final VitalType type;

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
                    VitalsChartWords.title(l10n, type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const AppAvatar(
                  size: 36,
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

/// 7D / 30D / 90D / 365D.
class VitalsRangeSelector extends StatelessWidget {
  const VitalsRangeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final VitalChartRange selected;
  final ValueChanged<VitalChartRange> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          for (final range in VitalChartRange.values)
            Expanded(
              child: _RangeButton(
                key: Key(
                  'vitals-chart-range-${VitalsChartData.daysFor(range)}',
                ),
                label: l10n.vitalsChartRange(VitalsChartData.daysFor(range)),
                selected: range == selected,
                onTap: () => onSelected(range),
              ),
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
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.formAccent : AppColors.surface,
            borderRadius: BorderRadius.circular(9),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.surface : AppColors.formAccent,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the chart area shows.
enum VitalsChartState { loading, noProfile, failed, ready }

/// The chart with its title, average, legend, the picked reading and a hint.
class VitalsChartCard extends StatelessWidget {
  const VitalsChartCard({
    super.key,
    required this.type,
    required this.state,
    required this.readings,
    required this.selected,
    required this.onSelected,
    required this.onRetry,
  });

  final VitalType type;
  final VitalsChartState state;
  final List<VitalChartReading> readings;
  final VitalChartReading? selected;
  final ValueChanged<VitalChartReading> onSelected;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final latest = VitalsChartData.latest(readings);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart_rounded,
                color: AppColors.headerDark,
                size: 21,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  VitalsChartWords.series(l10n, type),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.vitalsChartAvg(
                  VitalsChartData.averageLabel(type, readings),
                ),
                key: const Key('vitals-chart-average'),
                style: const TextStyle(
                  color: AppColors.formAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Legend(type: type),
          const SizedBox(height: 10),
          SizedBox(height: 190, child: _body(context, l10n, latest)),
          if (selected != null) ...[
            const SizedBox(height: 10),
            _SelectedReading(type: type, reading: selected!),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.touch_app_outlined,
                color: AppColors.formAccent,
                size: 15,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  l10n.vitalsChartTapHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    VitalChartReading? latest,
  ) {
    switch (state) {
      case VitalsChartState.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.formAccent),
        );
      case VitalsChartState.noProfile:
        return _message(l10n.vitalsErrNoProfile);
      case VitalsChartState.failed:
        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.vitalsLoadFailed,
                  key: const Key('vitals-chart-error'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 13,
                  ),
                ),
                TextButton(
                  key: const Key('vitals-chart-retry'),
                  onPressed: onRetry,
                  child: Text(l10n.vitalsRetry),
                ),
              ],
            ),
          ),
        );
      case VitalsChartState.ready:
        if (readings.isEmpty) return _message(l10n.vitalsChartNoReadings);
        return VitalsLineChart(
          type: type,
          readings: readings,
          selected: selected,
          onSelected: onSelected,
          semanticsLabel: latest == null
              ? null
              : l10n.vitalsChartSemantics(
                  VitalsChartWords.title(l10n, type),
                  VitalsChartData.readingValue(type, latest),
                  VitalsChartData.unitFor(type),
                ),
        );
    }
  }

  Widget _message(String text) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.type});

  final VitalType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reference = VitalsChartWords.reference(l10n, type);

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (type == VitalType.bloodPressure) ...[
          _dot(AppColors.headerDark, l10n.vitalsChartSystolic),
          _dot(AppColors.formAccent, l10n.vitalsChartDiastolic),
        ] else
          _dot(AppColors.formAccent, VitalsChartWords.series(l10n, type)),
        if (reference != null) _band(reference),
      ],
    );
  }

  Widget _dot(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.formSubtitle,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _band(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 7,
          decoration: BoxDecoration(
            color: AppColors.successBackground,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.success,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SelectedReading extends StatelessWidget {
  const _SelectedReading({required this.type, required this.reading});

  final VitalType type;
  final VitalChartReading reading;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    return Container(
      key: const Key('vitals-chart-selected'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.successBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.analytics_outlined,
            color: AppColors.formAccent,
            size: 18,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              DateFormat.yMMMd(locale).add_jm().format(reading.recordedAt),
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${VitalsChartData.readingValue(type, reading)} '
            '${VitalsChartData.unitFor(type)}',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// The newest reading in the window, its status, time and any real pulse.
class VitalsLatestCard extends StatelessWidget {
  const VitalsLatestCard({super.key, required this.type, required this.latest});

  final VitalType type;
  final VitalChartReading? latest;

  String _when(BuildContext context, AppLocalizations l10n, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final sameDay =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return sameDay
        ? l10n.vitalsChartToday(DateFormat.jm(locale).format(date))
        : DateFormat.yMMMd(locale).add_jm().format(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reading = latest;

    if (reading == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(),
        child: Text(
          l10n.vitalsChartNoLatest,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
        ),
      );
    }

    final pulse = reading.pulse;
    final status = VitalsChartData.statusFor(type, reading);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vitalsChartLatest,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 4,
                  children: [
                    Text(
                      VitalsChartData.readingValue(type, reading),
                      key: const Key('vitals-chart-latest-value'),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        VitalsChartData.unitFor(type),
                        style: const TextStyle(
                          color: AppColors.formAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _StatusBadge(status: status),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.formAccent,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _when(context, l10n, reading.recordedAt),
                        key: const Key('vitals-chart-latest-time'),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: AppColors.formAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (type == VitalType.bloodPressure && pulse != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    key: const Key('vitals-chart-pulse'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.error,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.vitalsChartPulse(pulse.round().toString()),
                            style: const TextStyle(
                              color: AppColors.formSubtitle,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final VitalChartStatus status;

  @override
  Widget build(BuildContext context) {
    final review = status == VitalChartStatus.review;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        key: const Key('vitals-chart-status'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: review
              ? AppColors.hintBackground
              : AppColors.successBackground,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          VitalsChartWords.status(AppLocalizations.of(context), status),
          style: TextStyle(
            color: review ? AppColors.hintAccent : AppColors.success,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A plain sentence on how the line moved and where the latest reading sits.
class VitalsTrendCard extends StatelessWidget {
  const VitalsTrendCard({
    super.key,
    required this.type,
    required this.readings,
    required this.range,
  });

  final VitalType type;
  final List<VitalChartReading> readings;
  final VitalChartRange range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(color: AppColors.successBackground),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: AppColors.formAccent,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  VitalsChartWords.trendSummary(l10n, type, readings, range),
                  key: const Key('vitals-chart-trend'),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  VitalsChartWords.trendDetail(l10n, type, readings),
                  key: const Key('vitals-chart-detail'),
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
