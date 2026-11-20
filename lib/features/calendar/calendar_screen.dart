import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/services/access_guard.dart';
import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import '../../core/constants/app_colors.dart';
import '../../models/dose.dart';
import '../../core/medicine_type.dart';
import 'adherence_detail_screen.dart';
import 'calendar_data.dart';
import 'calendar_range.dart';
import 'calendar_source.dart';
import 'missed_dose_reason_modal.dart';
import '../../widgets/app_avatar.dart';

/// The calendar of one profile: a month or week of coloured days (taken,
/// partly taken, missed), the doses of the chosen day, the reason for a missed
/// dose, and a way into Adherence Detail.
///
/// The data comes from [CalendarSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile selected in the app.
/// Days are cut in that profile's time zone, like Home does.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.source, this.profileId, this.clock});

  /// Where the doses come from (null = Firestore).
  final CalendarSource? source;

  /// The profile to show (null = the selected profile, followed when it
  /// changes).
  final String? profileId;

  /// The current time (tests give a fixed one; null = the real clock).
  final DateTime Function()? clock;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarSource _source = widget.source ?? FirebaseCalendarSource();

  DateTime _now() => (widget.clock ?? DateTime.now)();

  bool _monthView = true;

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  /// The person has moved to another day or month: "today" of the profile's
  /// zone must not pull them back.
  bool _moved = false;

  /// All doses of the visible month (live).
  List<Dose> _monthDoses = const [];

  StreamSubscription<List<Dose>>? _monthDosesSub;

  String? _profileId;

  /// The profile's time zone: days start and end there.
  tz.Location? _zone;

  bool _profileLoading = true;

  /// The profile or its zone could not be read (whole screen) / the month's
  /// doses could not be read (a bar above the calendar).
  Object? _profileError;
  Object? _monthError;

  static const List<String> _weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // ================= INIT =================

  @override
  void initState() {
    super.initState();

    final now = _now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _visibleMonth = DateTime(now.year, now.month);

    if (widget.profileId == null) {
      ProfileController.instance.addListener(_handleProfileChanged);
    }
    _load();
  }

  @override
  void dispose() {
    ProfileController.instance.removeListener(_handleProfileChanged);
    _monthDosesSub?.cancel();
    super.dispose();
  }

  String? get _currentProfileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  /// The controller also notifies for a new name or picture: only a different
  /// profile needs everything read again.
  void _handleProfileChanged() {
    if (_currentProfileId != _profileId) _load();
  }

  // ================= PROFILE + ZONE =================

  Future<void> _load() async {
    _monthDosesSub?.cancel();
    final id = _currentProfileId;

    if (id == null || id.isEmpty) {
      setState(() {
        _profileId = null;
        _zone = null;
        _profileLoading = false;
        _profileError = null;
        _monthError = null;
        _monthDoses = const [];
      });
      return;
    }

    setState(() {
      _profileId = id;
      _profileLoading = true;
      _profileError = null;
      _monthError = null;
      _monthDoses = const [];
    });

    try {
      final zone = await _source.zoneOf(id);
      if (!mounted || id != _profileId) return;

      setState(() {
        _zone = zone;
        if (!_moved) {
          // "Today" is the profile's today.
          final today = CalendarRange.today(zone, now: _now());
          _selectedDate = today;
          _visibleMonth = DateTime(today.year, today.month);
        }
        _profileLoading = false;
      });
      _subscribeMonthDoses();
    } catch (e) {
      AccessGuard.reportIfDenied(e);
      if (!mounted || id != _profileId) return;
      setState(() {
        _profileLoading = false;
        _profileError = e;
      });
    }
  }

  // ================= DOSE STREAM =================

  void _subscribeMonthDoses() {
    _monthDosesSub?.cancel();

    final id = _profileId;
    final zone = _zone;
    if (id == null || id.isEmpty || zone == null) {
      setState(() => _monthDoses = const []);
      return;
    }

    // The whole visible month in one query, cut in the profile's zone.
    final range = CalendarRange.days(
      zone,
      DateTime(_visibleMonth.year, _visibleMonth.month, 1),
      DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0),
    );

    _monthDosesSub = _source
        .watchDoses(id, range.startUtc, range.endUtc)
        .listen(
          (doses) {
            if (!mounted) return;
            setState(() {
              _monthDoses = doses;
              _monthError = null;
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!mounted) return;
            AccessGuard.reportIfDenied(error);
            // Keep the last doses on screen and say that they are not fresh.
            setState(() => _monthError = error);
          },
        );
  }

  /// The day of [dose] in the profile's zone.
  DateTime _dayOf(Dose dose) =>
      CalendarRange.dayOf(_zone ?? tz.UTC, dose.scheduledAt);

  /// Today in the profile's zone.
  DateTime get _today => CalendarRange.today(_zone ?? tz.UTC, now: _now());

  // ================= DATA (computed from _monthDoses) =================

  /// Doses for the currently selected date (mapped to UI model).
  List<DoseHistoryItem> get _selectedDateDoses {
    final dayDoses = _monthDoses
        .where((d) => _isSameDate(_dayOf(d), _selectedDate))
        .toList();
    return dayDoses.map(_doseToHistoryItem).toList();
  }

  int get _daysInVisibleMonth {
    return DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
  }

  // ================= DOSE → UI MAPPING =================

  DoseHistoryItem _doseToHistoryItem(Dose dose) {
    return DoseHistoryItem(
      id: dose.id,
      medicineName: dose.medName,
      strength: '',
      subtitle: dose.doseLabel ?? '',
      time: _formatTime(dose.scheduledAt.toLocal()),
      status: _mapDoseStatus(dose),
      medicineType: MedicineType.tablet,
      missedReason: dose.reasonText,
    );
  }

  DoseHistoryStatus _mapDoseStatus(Dose dose) {
    switch (dose.status) {
      case DoseStatus.taken:
        return DoseHistoryStatus.taken;
      case DoseStatus.skipped:
      case DoseStatus.missed:
        return DoseHistoryStatus.missed;
      case DoseStatus.snoozed:
        return DoseHistoryStatus.pending;
      case DoseStatus.pending:
        final now = _now();
        final scheduledLocal = dose.scheduledAt.toLocal();
        if (scheduledLocal.isAfter(now)) {
          return DoseHistoryStatus.upcoming;
        }
        if (dose.isOverdue) {
          return DoseHistoryStatus.missed;
        }
        return DoseHistoryStatus.pending;
    }
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $amPm';
  }

  // ================= ADHERENCE (real computation) =================

  DayAdherenceStatus _computeAdherence(DateTime date) {
    final dayDoses = _monthDoses
        .where((d) => _isSameDate(_dayOf(d), date))
        .where((d) => !d.isPrn) // PRN never counts
        .toList();

    if (dayDoses.isEmpty) return DayAdherenceStatus.none;

    int taken = 0, missed = 0;

    for (final dose in dayDoses) {
      final uiStatus = _mapDoseStatus(dose);
      if (uiStatus == DoseHistoryStatus.taken) {
        taken++;
      } else if (uiStatus == DoseHistoryStatus.missed) {
        missed++;
      }
      // pending / upcoming don't count toward day status until resolved
    }

    // Nothing resolved yet — day is "no data" (still upcoming/pending).
    if (taken == 0 && missed == 0) return DayAdherenceStatus.none;

    if (taken > 0 && missed == 0) return DayAdherenceStatus.taken;
    if (taken == 0 && missed > 0) return DayAdherenceStatus.missed;
    return DayAdherenceStatus.partial;
  }

  // ================= DATE HELPERS =================

  bool _isSameDate(DateTime first, DateTime second) {
    return CalendarData.isSameDate(first, second);
  }

  DateTime _clampedDateForMonth(int year, int month, int preferredDay) {
    final lastDay = DateTime(year, month + 1, 0).day;

    final day = preferredDay > lastDay ? lastDay : preferredDay;

    return DateTime(year, month, day);
  }

  // ================= NAVIGATION =================

  void _previousPeriod() {
    _moved = true;
    if (_monthView) {
      final previousMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month - 1,
      );

      final selected = _clampedDateForMonth(
        previousMonth.year,
        previousMonth.month,
        _selectedDate.day,
      );

      setState(() {
        _visibleMonth = previousMonth;
        _selectedDate = selected;
      });

      _subscribeMonthDoses();

      return;
    }

    final selected = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day - 7,
    );

    setState(() {
      _selectedDate = selected;

      _visibleMonth = DateTime(selected.year, selected.month);
    });

    _subscribeMonthDoses();
  }

  void _nextPeriod() {
    _moved = true;
    if (_monthView) {
      final nextMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);

      final selected = _clampedDateForMonth(
        nextMonth.year,
        nextMonth.month,
        _selectedDate.day,
      );

      setState(() {
        _visibleMonth = nextMonth;
        _selectedDate = selected;
      });

      _subscribeMonthDoses();

      return;
    }

    final selected = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + 7,
    );

    setState(() {
      _selectedDate = selected;

      _visibleMonth = DateTime(selected.year, selected.month);
    });

    _subscribeMonthDoses();
  }

  void _goToToday() {
    final today = _today;
    _moved = false;

    setState(() {
      _selectedDate = today;

      _visibleMonth = DateTime(today.year, today.month);
    });

    _subscribeMonthDoses();
  }

  void _selectDate(DateTime date) {
    _moved = true;
    setState(() {
      _selectedDate = date;

      _visibleMonth = DateTime(date.year, date.month);
    });

    // If user navigates to a different month via cell tap, resubscribe.
    _subscribeMonthDoses();
  }

  // ================= VIEW SWITCH =================

  void _showMonthView() {
    setState(() {
      _monthView = true;

      _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month);
    });

    _subscribeMonthDoses();
  }

  void _showWeekView() {
    setState(() {
      _monthView = false;
    });

    _subscribeMonthDoses();
  }

  // ================= USER ACTIONS =================

  void _openAdherenceDetail() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdherenceDetailScreen(initialEndDate: _selectedDate),
      ),
    );
  }

  // ============================================================
  // MISSED DOSE REASON → FIRESTORE PERSISTENCE
  // ============================================================

  Future<void> _openMissedDoseReason(DoseHistoryItem dose) async {
    // Only missed doses should enter this flow.
    if (dose.status != DoseHistoryStatus.missed) {
      return;
    }

    final result = await showMissedDoseReasonModal(
      context,
      dose: dose,
      doseDate: _selectedDate,
    );

    if (!mounted || result == null) {
      // Closed, dismissed or "Skip for now": nothing is saved.
      return;
    }

    // ================= PERSIST TO FIRESTORE =================
    // The modal's reason type becomes the stored reason code.
    final reasonCode = _mapReasonType(result.type);

    // The reason text and the note are stored as one text.
    final reasonText = result.reasonText;
    final note = result.note;

    final parts = <String>[
      if (reasonText.isNotEmpty) reasonText,
      if (note != null && note.isNotEmpty) note,
    ];
    final combinedText = parts.isEmpty ? null : parts.join(' — ');

    final profileId = _profileId ?? '';
    if (profileId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).medsNoProfile)),
        );
      return;
    }

    try {
      final outcome = await queuedWrite(
        () => _source.saveMissedReason(
          profileId: profileId,
          doseId: dose.id,
          reason: reasonCode,
          reasonText: combinedText,
        ),
      );

      if (!mounted) return;
      final saved = 'Reason saved: ${result.reasonText}';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              outcome == SaveOutcome.queued
                  ? '$saved\n${AppLocalizations.of(context).savedQueuedNotice}'
                  : saved,
            ),
          ),
        );
      // Stream will auto-refresh _monthDoses → UI updates.
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppErrorText.of(AppLocalizations.of(context), e)),
          ),
        );
    }
  }

  /// Map modal's reason type → Firestore MissedDoseReason enum.
  /// Uses string matching so it works regardless of the modal's
  /// exact enum name.
  MissedDoseReason _mapReasonType(dynamic type) {
    final name = (type?.name ?? '').toString().toLowerCase();

    if (name.contains('forgot')) return MissedDoseReason.forgot;
    if (name.contains('side')) return MissedDoseReason.sideEffect;
    if (name.contains('out') ||
        name.contains('stock') ||
        name.contains('ran')) {
      return MissedDoseReason.ranOut;
    }
    return MissedDoseReason.other;
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    if (_profileLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: SkeletonList(count: 4),
          ),
        ),
      );
    }

    if (_profileError != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ErrorRetryView(
            error: AppException.fromAny(_profileError!),
            retryKey: const Key('calendar-retry'),
            onRetry: _load,
          ),
        ),
      );
    }

    // No profile selected.
    if (_profileId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.person_outline,
                  size: 64,
                  color: AppColors.fieldHint,
                ),
                SizedBox(height: 16),
                Text(
                  'No profile found',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please login or select a profile to view your calendar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          if (_monthError != null)
            _MonthErrorBar(error: _monthError!, onRetry: _subscribeMonthDoses),
          _buildHeader(),

          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
                  child: Column(
                    children: [
                      _buildCalendarCard(),

                      const SizedBox(height: 12),

                      _buildSelectedDateCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            children: [
              // ================= TOP ROW =================

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Calendar',
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () {
                          // TODO Backend:
                          // Current user/member ka notification
                          // center / unread alerts load karne hain.
                        },
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.surface,
                        ),
                      ),

                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.notificationDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const AppAvatar(
                    size: 34,
                    ringColor: AppColors.surface,
                    ringWidth: 2,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // ================= MONTH / WEEK =================
              Container(
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.calendarToggleBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _viewButton(
                        title: 'Month',
                        selected: _monthView,
                        onTap: _showMonthView,
                      ),
                    ),

                    Expanded(
                      child: _viewButton(
                        title: 'Week',
                        selected: !_monthView,
                        onTap: _showWeekView,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ================= PERIOD NAV =================
              Row(
                children: [
                  _circleButton(
                    Icons.chevron_left_rounded,
                    onTap: _previousPeriod,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      _monthView
                          ? '${_monthNames[_visibleMonth.month - 1]} '
                                '${_visibleMonth.year}'
                          : _weekHeaderText(),
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  _circleButton(
                    Icons.chevron_right_rounded,
                    onTap: _nextPeriod,
                  ),

                  const SizedBox(width: 14),

                  InkWell(
                    onTap: _goToToday,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.calendarHeaderButton,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          color: AppColors.surface,
                          fontSize: 11,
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

  // ================= WEEK HEADER TEXT =================

  String _weekHeaderText() {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day - (_selectedDate.weekday - 1),
    );

    final end = DateTime(start.year, start.month, start.day + 6);

    if (start.month == end.month && start.year == end.year) {
      return '${_shortMonthNames[start.month - 1]} '
          '${start.day} - ${end.day}, '
          '${start.year}';
    }

    if (start.year == end.year) {
      return '${_shortMonthNames[start.month - 1]} '
          '${start.day} - '
          '${_shortMonthNames[end.month - 1]} '
          '${end.day}, ${start.year}';
    }

    return '${_shortMonthNames[start.month - 1]} '
        '${start.day}, ${start.year} - '
        '${_shortMonthNames[end.month - 1]} '
        '${end.day}, ${end.year}';
  }

  // ================= VIEW BUTTON =================

  Widget _viewButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : AppColors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? AppColors.formAccent : AppColors.headerSubtext,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ================= PERIOD BUTTON =================

  Widget _circleButton(IconData icon, {required VoidCallback onTap}) {
    return Material(
      color: AppColors.calendarCircleButton,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 18, color: AppColors.surface),
        ),
      ),
    );
  }

  // ============================================================
  // CALENDAR CARD
  // ============================================================

  Widget _buildCalendarCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // ================= WEEKDAY LABELS =================

          Row(
            children: _weekDays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.calendarWeekdayText,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),

          if (_monthView) _buildMonthGrid() else _buildWeekGrid(),

          const SizedBox(height: 14),

          // ================= LEGEND =================
          const Wrap(
            spacing: 12,
            runSpacing: 5,
            alignment: WrapAlignment.center,
            children: [
              _Legend(color: AppColors.calendarTaken, text: 'Taken'),
              _Legend(color: AppColors.calendarPartial, text: 'Partial'),
              _Legend(color: AppColors.calendarMissed, text: 'Missed'),
              _Legend(color: AppColors.calendarToday, text: 'Today'),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MONTH GRID
  // ============================================================

  Widget _buildMonthGrid() {
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);

    final leadingEmptyCells = firstDay.weekday - 1;

    final daysInMonth = _daysInVisibleMonth;

    final requiredCells = leadingEmptyCells + daysInMonth;

    final rows = (requiredCells / 7).ceil();

    final totalCells = rows * 7;

    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final day = index - leadingEmptyCells + 1;

        if (day < 1 || day > daysInMonth) {
          return const SizedBox.shrink();
        }

        final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);

        return _dateCell(date);
      },
    );
  }

  // ============================================================
  // WEEK GRID
  // ============================================================

  Widget _buildWeekGrid() {
    final startOfWeek = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day - (_selectedDate.weekday - 1),
    );

    return Row(
      children: List.generate(7, (index) {
        final date = DateTime(
          startOfWeek.year,
          startOfWeek.month,
          startOfWeek.day + index,
        );

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 3,
              right: index == 6 ? 0 : 3,
            ),
            child: AspectRatio(aspectRatio: 1, child: _dateCell(date)),
          ),
        );
      }),
    );
  }

  // ============================================================
  // DATE CELL
  // ============================================================

  Widget _dateCell(DateTime date) {
    final selected = _isSameDate(date, _selectedDate);

    final today = _isSameDate(date, _today);

    final adherence = _computeAdherence(date);

    Color background;
    Color foreground;

    switch (adherence) {
      case DayAdherenceStatus.taken:
        background = AppColors.calendarTakenBackground;
        foreground = AppColors.calendarTaken;
        break;

      case DayAdherenceStatus.partial:
        background = AppColors.calendarPartialBackground;
        foreground = AppColors.calendarPartial;
        break;

      case DayAdherenceStatus.missed:
        background = AppColors.calendarMissedBackground;
        foreground = AppColors.calendarMissed;
        break;

      case DayAdherenceStatus.none:
        background = AppColors.calendarNoDataBackground;
        foreground = AppColors.calendarNoDataText;
        break;
    }

    // Today has its own visual state.
    if (today) {
      background = AppColors.calendarToday;
      foreground = AppColors.surface;
    }

    // Selected state has highest priority.
    if (selected) {
      background = AppColors.formAccent;
      foreground = AppColors.surface;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _selectDate(date),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? Border.all(color: AppColors.headerDark, width: 2)
              : today
              ? Border.all(color: AppColors.calendarToday)
              : null,
        ),
        child: Text(
          '${date.day}',
          style: TextStyle(
            color: foreground,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SELECTED DATE CARD
  // ============================================================

  Widget _buildSelectedDateCard() {
    final today = _isSameDate(_selectedDate, _today);

    final dateText =
        '${_shortMonthNames[_selectedDate.month - 1]} '
        '${_selectedDate.day}';

    final doses = _selectedDateDoses;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
          // ================= DATE HEADER =================

          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.calendarTaken,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  today
                      ? 'Today · $dateText'
                      : '$dateText · ${_selectedDate.year}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.successBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${doses.length} doses',
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ================= DOSES =================
          if (doses.isEmpty) _buildNoDoses() else ...doses.map(_doseTile),

          const SizedBox(height: 4),

          // ================= ADHERENCE DETAIL =================
          TextButton(
            onPressed: _openAdherenceDetail,
            child: const Text(
              'View Full Adherence Report  →',
              style: TextStyle(color: AppColors.formAccent, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // ================= NO DOSES =================

  Widget _buildNoDoses() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22),
      alignment: Alignment.center,
      child: const Text(
        'No doses scheduled for this day',
        style: TextStyle(color: AppColors.fieldHint, fontSize: 10),
      ),
    );
  }

  // ============================================================
  // DOSE TILE
  //
  // Missed dose tap → Missed Dose Reason modal → Firestore persist.
  // Taken/Pending/Upcoming dose → no reason modal.
  // ============================================================

  Widget _doseTile(DoseHistoryItem dose) {
    final statusColor = _statusColor(dose.status);

    final missed = dose.status == DoseHistoryStatus.missed;

    return InkWell(
      onTap: missed ? () => _openMissedDoseReason(dose) : null,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.calendarDoseBackground,
          borderRadius: BorderRadius.circular(11),
          border: missed
              ? Border.all(
                  color: AppColors.calendarMissed.withValues(alpha: 0.25),
                )
              : null,
        ),
        child: Row(
          children: [
            // ================= MEDICINE IMAGE =================

            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: dose.medicineImageAsset != null
                  ? Image.asset(
                      dose.medicineImageAsset!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          _medicineTypeIcon(dose.medicineType),
                          color: statusColor,
                          size: 19,
                        );
                      },
                    )
                  : Icon(
                      _medicineTypeIcon(dose.medicineType),
                      color: statusColor,
                      size: 19,
                    ),
            ),

            const SizedBox(width: 9),

            // ================= MEDICINE INFO =================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dose.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    dose.subtitle,
                    style: const TextStyle(
                      color: AppColors.formSubtitle,
                      fontSize: 8,
                    ),
                  ),

                  if (missed) ...[
                    const SizedBox(height: 3),

                    Text(
                      dose.missedReason != null
                          ? 'Tap to update missed-dose reason'
                          : 'Tap to add missed-dose reason',
                      style: const TextStyle(
                        color: AppColors.calendarMissed,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 7),

            // ================= TIME =================
            Text(
              dose.time,
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(width: 7),

            // ================= STATUS =================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                dose.statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= STATUS COLOR =================

  Color _statusColor(DoseHistoryStatus status) {
    switch (status) {
      case DoseHistoryStatus.taken:
        return AppColors.calendarTaken;

      case DoseHistoryStatus.missed:
        return AppColors.calendarMissed;

      case DoseHistoryStatus.pending:
        return AppColors.statusPendingText;

      case DoseHistoryStatus.upcoming:
        return AppColors.statusUpcoming;
    }
  }

  // ================= MEDICINE FALLBACK ICON =================

  IconData _medicineTypeIcon(MedicineType type) {
    switch (type) {
      case MedicineType.tablet:
        return Icons.medication_outlined;

      case MedicineType.capsule:
        return Icons.medication_outlined;

      case MedicineType.liquid:
        return Icons.medication_liquid_outlined;

      case MedicineType.drops:
        return Icons.opacity_outlined;

      case MedicineType.injection:
        return Icons.vaccines_outlined;
    }
  }
}

// ============================================================
// LEGEND
// ============================================================

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 4),

        Text(
          text,
          style: const TextStyle(
            fontSize: 8,
            color: AppColors.calendarLegendText,
          ),
        ),
      ],
    );
  }
}

/// A slim bar above the calendar: the month could not be refreshed.
class _MonthErrorBar extends StatelessWidget {
  const _MonthErrorBar({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.hintBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            key: const Key('calendar-month-error'),
            children: [
              Expanded(
                child: Text(
                  AppErrorText.of(l10n, error),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (AppErrorText.canRetry(error))
                TextButton(
                  key: const Key('calendar-month-retry'),
                  onPressed: onRetry,
                  child: Text(l10n.appErrorRetry),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
