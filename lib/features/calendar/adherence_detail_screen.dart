import '../../core/reports/report_range.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/services/access_guard.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import '../../main_shell.dart';
import '../../models/dose.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../reports/report_preview_screen.dart';
import '../../l10n/app_localizations.dart';
import '../../core/medicine_type.dart';
import '../../widgets/medicine_photo.dart';
import '../../core/reports/report_models.dart';
import 'adherence_data.dart';
import 'adherence_figures.dart';
import 'calendar_range.dart';
import 'calendar_source.dart';

/// Adherence Detail: how well one profile took its doses over a range (7, 30,
/// 90 days or a custom one), overall and per medicine, with a medicine filter
/// and a way into the Report Builder.
///
/// Only resolved doses count (taken, skipped, missed, or overdue). The data
/// comes from [CalendarSource] for ONE profile: [profileId], or the profile
/// selected in the app. Days are cut in that profile's time zone.
class AdherenceDetailScreen extends StatefulWidget {
  const AdherenceDetailScreen({
    super.key,
    this.initialEndDate,
    this.source,
    this.profileId,
    this.clock,
  });

  /// The current time (tests give a fixed one; null = the real clock).
  final DateTime Function()? clock;

  /// Where the doses come from (null = Firestore).
  final CalendarSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  final DateTime? initialEndDate;

  @override
  State<AdherenceDetailScreen> createState() => _AdherenceDetailScreenState();
}

class _AdherenceDetailScreenState extends State<AdherenceDetailScreen> {
  AdherenceRange _selectedRange = AdherenceRange.sevenDays;

  DateTimeRangeValue? _customRange;

  /// The medicine the figures are narrowed to (null = all).
  String? _medicationId;

  late DateTime _endDate;

  late final CalendarSource _source = widget.source ?? FirebaseCalendarSource();

  String? _profileId;

  /// The profile's time zone: days start and end there.
  tz.Location? _zone;

  /// True while the profile, its zone and the doses are being read.
  bool _loading = true;

  /// Why the doses could not be read (null = fine).
  Object? _error;

  /// The doses of the chosen range (read again when the range changes).
  List<Dose> _periodDoses = const [];

  /// The doses of the period just before, to compare with (null when they
  /// could not be read: the comparison is then left out).
  List<Dose>? _previousDoses;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    final source = widget.initialEndDate ?? DateTime.now();

    _endDate = DateTime(source.year, source.month, source.day);

    _loadAll();
  }

  // ============================================================
  // PROFILE, ZONE AND DOSES
  // ============================================================

  Future<void> _loadAll() async {
    final id = widget.profileId ?? ProfileController.instance.memberId;
    if (id == null || id.isEmpty) {
      setState(() {
        _error = const AppException(
          type: AppExceptionType.unknown,
          message: 'No profile selected',
        );
        _loading = false;
      });
      return;
    }

    setState(() {
      _profileId = id;
      _loading = true;
      _error = null;
    });

    try {
      _zone ??= await _source.zoneOf(id);
      if (!mounted) return;
      await _loadDoses();
    } catch (e) {
      AccessGuard.reportIfDenied(e);
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// Reads the doses of the chosen range (also on every change of range).
  Future<void> _loadDoses() async {
    final id = _profileId;
    final zone = _zone;
    if (id == null || id.isEmpty || zone == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final range = CalendarRange.days(zone, _startDate, _effectiveEndDate);
      final doses = await _source.getDoses(id, range.startUtc, range.endUtc);

      // The period before, as long as this one. Only a comparison: if it
      // cannot be read the figures still show, without it.
      List<Dose>? previous;
      try {
        final before = AdherenceData.previousPeriod(
          _startDate,
          _effectiveEndDate,
        );
        final r = CalendarRange.days(zone, before.start, before.end);
        previous = await _source.getDoses(id, r.startUtc, r.endUtc);
      } catch (_) {
        previous = null;
      }

      if (!mounted) return;
      setState(() {
        _periodDoses = doses;
        _previousDoses = previous;
        // A medicine that is not in this period any more cannot stay chosen.
        if (_medicationId != null &&
            !doses.any((d) => d.medicationId == _medicationId)) {
          _medicationId = null;
        }
        _loading = false;
      });
    } catch (e) {
      AccessGuard.reportIfDenied(e);
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  // ============================================================
  // FIGURES
  // ============================================================

  DateTime get _startDate {
    return AdherenceData.rangeStart(
      range: _selectedRange,
      endDate: _endDate,
      customRange: _customRange,
    );
  }

  DateTime get _effectiveEndDate {
    if (_selectedRange == AdherenceRange.custom && _customRange != null) {
      return _customRange!.end;
    }

    return _endDate;
  }

  AdherenceFigures get _figures => AdherenceFigures.build(
    doses: _periodDoses,
    previous: _previousDoses,
    now: widget.clock?.call() ?? DateTime.now(),
    medicationId: _medicationId,
  );

  // ============================================================
  // RANGE
  // ============================================================

  Future<void> _selectRange(AdherenceRange range) async {
    if (range != AdherenceRange.custom) {
      setState(() {
        _selectedRange = range;
        _customRange = null;
      });

      _loadDoses();

      return;
    }

    final initialStart = DateTime(
      _endDate.year,
      _endDate.month,
      _endDate.day - 6,
    );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(_endDate.year - 5),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: initialStart, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.formAccent,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedRange = AdherenceRange.custom;

      _customRange = DateTimeRangeValue(start: picked.start, end: picked.end);

      _endDate = picked.end;
    });

    _loadDoses();
  }

  // ============================================================
  // EXPORT
  // ============================================================

  void _exportToReports() {
    // Opens the Report Builder with the range chosen here.
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          initialRange: ReportRange.custom(_startDate, _effectiveEndDate),
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void _onBottomNavigationTap(int index) {
    // A child of the Calendar tab: the bottom bar opens the chosen tab.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: Column(
        children: [
          _buildHeader(),

          Expanded(child: _buildBodyContent()),
        ],
      ),

      // Calendar is index 2.
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  /// Loading, error or the figures (the header always shows, so the range
  /// buttons stay reachable).
  Widget _buildBodyContent() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: SkeletonList(count: 3),
      );
    }

    if (_error != null) {
      return ErrorRetryView(
        error: _error,
        retryKey: const Key('adherence-retry'),
        onRetry: _loadAll,
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
          child: Column(
            children: [
              _buildOverallCard(),

              const SizedBox(height: 14),

              _buildMedicationCard(),

              const SizedBox(height: 14),

              _buildExportButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 15),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.surface,
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 4),

                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).adherenceTitle,
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  FilledButton(
                    onPressed: _exportToReports,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.formAccent,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context).adherenceExport,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _rangeButton(
                      label: AppLocalizations.of(context).adherenceRange7,
                      range: AdherenceRange.sevenDays,
                    ),
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: _rangeButton(
                      label: AppLocalizations.of(context).adherenceRange30,
                      range: AdherenceRange.thirtyDays,
                    ),
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: _rangeButton(
                      label: AppLocalizations.of(context).adherenceRange90,
                      range: AdherenceRange.ninetyDays,
                    ),
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: _rangeButton(
                      label: AppLocalizations.of(context).adherenceRangeCustom,
                      range: AdherenceRange.custom,
                      icon: Icons.calendar_month_outlined,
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

  Widget _rangeButton({
    required String label,
    required AdherenceRange range,
    IconData? icon,
  }) {
    final selected = _selectedRange == range;

    return GestureDetector(
      onTap: () => _selectRange(range),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.surface
              : AppColors.calendarToggleBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected
                    ? AppColors.formAccent
                    : AppColors.headerSubtext,
              ),

              const SizedBox(width: 4),
            ],

            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected
                      ? AppColors.formAccent
                      : AppColors.headerSubtext,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // OVERALL
  // ============================================================

  Widget _buildOverallCard() {
    final l10n = AppLocalizations.of(context);
    final figures = _figures;
    final total = figures.total;
    final change = figures.change;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adherenceOverall,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      _rangeSubtitle,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 14),

                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${total.percent}',
                            style: const TextStyle(
                              color: AppColors.formAccent,
                              fontSize: 36,
                              height: 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const TextSpan(
                            text: '%',
                            style: TextStyle(
                              color: AppColors.formAccent,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Only when the period before had doses to compare with.
                    if (change != null)
                      Text(
                        key: const Key('adherence-change'),
                        l10n.adherenceVsPrevious(
                          '${change > 0 ? '+' : ''}$change%',
                        ),
                        style: TextStyle(
                          color: change >= 0
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),

              _buildGoalRing(total),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _summaryBox(
                  value: total.taken,
                  label: l10n.adherenceTaken,
                  icon: Icons.check_rounded,
                  color: AppColors.calendarTaken,
                  background: AppColors.adherenceTakenBackground,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _summaryBox(
                  value: total.missed,
                  label: l10n.adherenceMissed,
                  icon: Icons.close_rounded,
                  color: AppColors.calendarMissed,
                  background: AppColors.adherenceMissedBackground,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _summaryBox(
                  value: total.skipped,
                  label: l10n.adherenceSkipped,
                  icon: Icons.skip_next_rounded,
                  color: AppColors.adherenceSkipped,
                  background: AppColors.adherenceSkippedBackground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _rangeSubtitle {
    final l10n = AppLocalizations.of(context);
    final medicine = _medicationId == null
        ? l10n.adherenceAllMedications
        : _medicationName(_medicationId!);
    return '$_rangeLabel · $medicine';
  }

  String _medicationName(String id) {
    for (final m in _figures.medications) {
      if (m.medicationId == id) return m.name;
    }
    return '';
  }

  String get _rangeLabel {
    final l10n = AppLocalizations.of(context);
    switch (_selectedRange) {
      case AdherenceRange.sevenDays:
        return l10n.adherenceLast7;

      case AdherenceRange.thirtyDays:
        return l10n.adherenceLast30;

      case AdherenceRange.ninetyDays:
        return l10n.adherenceLast90;

      case AdherenceRange.custom:
        final format = DateFormat.yMMMd(
          Localizations.localeOf(context).toString(),
        );
        return l10n.adherenceCustomRange(
          format.format(_startDate),
          format.format(_effectiveEndDate),
        );
    }
  }

  Widget _buildGoalRing(AdherenceCounts total) {
    const goal = AdherenceData.goalPercent;

    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: CircularProgressIndicator(
              value: total.progress,
              strokeWidth: 7,
              backgroundColor: AppColors.progressTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.formAccent,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${total.percent}%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                AppLocalizations.of(context).adherenceGoal(goal),
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryBox({
    required int value,
    required String label,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.surface, size: 18),
          ),

          const SizedBox(height: 7),

          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 17,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.formSubtitle, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PER MEDICATION
  // ============================================================

  Widget _buildMedicationCard() {
    final l10n = AppLocalizations.of(context);
    final all = _figures.medications;
    final meds = _medicationId == null
        ? all
        : all.where((m) => m.medicationId == _medicationId).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.adherencePerMedication,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              _buildMedicationFilter(),
            ],
          ),

          const SizedBox(height: 16),

          if (meds.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Text(
                l10n.adherenceNoData,
                style: const TextStyle(
                  color: AppColors.fieldHint,
                  fontSize: 13,
                ),
              ),
            )
          else
            ...meds.map(
              (med) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _medicationRow(med),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMedicationFilter() {
    final l10n = AppLocalizations.of(context);
    final meds = _figures.medications;
    final label = _medicationId == null
        ? l10n.adherenceAllMeds
        : _medicationName(_medicationId!);

    return PopupMenuButton<String?>(
      key: const Key('adherence-filter'),
      tooltip: l10n.adherenceFilterTooltip,
      color: AppColors.surface,
      onSelected: (value) => setState(() => _medicationId = value),
      itemBuilder: (context) {
        return [
          PopupMenuItem<String?>(
            value: null,
            child: Text(
              l10n.adherenceAllMeds,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),

          ...meds.map(
            (med) => PopupMenuItem<String?>(
              value: med.medicationId,
              child: Text(
                med.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ];
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, maxWidth: 170),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(width: 4),

            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.formSubtitle,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _medicationRow(MedicationFigures med) {
    final l10n = AppLocalizations.of(context);
    final counts = med.counts;
    final color = _adherenceColor(counts.percent);
    final breakdown = [
      l10n.adherenceTakenCount(counts.taken),
      if (counts.missed > 0) l10n.adherenceMissedCount(counts.missed),
      if (counts.skipped > 0) l10n.adherenceSkippedCount(counts.skipped),
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicinePhoto(type: MedicineType.tablet, size: 44),

        const SizedBox(width: 11),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      med.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Text(
                    '${counts.percent}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 7),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: counts.progress,
                  minHeight: 6,
                  backgroundColor: AppColors.progressTrackLight,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),

              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      breakdown,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  if (med.doseLabel.isNotEmpty) ...[
                    const SizedBox(width: 6),

                    Text(
                      med.doseLabel,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _adherenceColor(int percent) {
    if (percent >= 85) {
      return AppColors.calendarTaken;
    }

    if (percent >= 70) {
      return AppColors.adherenceSkipped;
    }

    return AppColors.calendarMissed;
  }

  // ============================================================
  // EXPORT
  // ============================================================

  /// The three-bar chart icon (green, red, blue).
  Widget _buildExportBarsIcon() {
    return SizedBox(
      width: 25,
      height: 23,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 5,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.adherenceExportGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(width: 3),

          Container(
            width: 5,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.adherenceExportRed,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(width: 3),

          Container(
            width: 5,
            height: 17,
            decoration: BoxDecoration(
              color: AppColors.adherenceExportBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _exportToReports,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.formAccent,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.formAccent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Row(
          children: [
            _buildExportBarsIcon(),

            const SizedBox(width: 9),

            Expanded(
              child: Text(
                AppLocalizations.of(context).adherenceExportView,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
