import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/doctors/appointment_models.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/services/appointment_reminders.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/pro_gate_widgets.dart';
import '../../widgets/skeleton.dart';
import '../doctors/doctors_screen.dart';
import 'add_appointment_screen.dart';
import 'appointments_source.dart';
import 'doctor_notes_screen.dart';
import '../../core/profile/profile_access.dart';

/// Appointments: upcoming and past appointments of one profile, with the
/// doctors and the "questions for my doctor" list one tap away.
///
/// An appointment is Upcoming or Past by its date, so it moves to Past by
/// itself once its time has gone. Adding is part of the Solo plan; when the
/// plan does not allow it the plan dialog is shown instead.
///
/// The data comes from [AppointmentsSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile selected in the app.
/// The upcoming ones (soonest 300) and the newest 100 past ones are read.
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({
    super.key,
    this.source,
    this.profileId,
    this.clock,
  });

  /// Where the appointments come from (null = Firestore).
  final AppointmentsSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  /// "Now" (null = the real time); a test gives a fixed one.
  final DateTime Function()? clock;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentsSource _source =
      widget.source ?? FirebaseAppointmentsSource();

  bool _showUpcoming = true;
  AppointmentsSnapshot? _data;
  bool _loading = true;
  bool _failed = false;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) {
      setState(() {
        _loading = false;
        _data = const AppointmentsSnapshot(appointments: []);
      });
      return;
    }

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final data = await _source.load(profileId, now: _now);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Appointments: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  bool get _canWrite => _data?.canWrite ?? true;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  /// Upcoming: soonest first. Past: newest first.
  List<Appointment> get _filtered {
    final now = _now;
    final items = (_data?.appointments ?? const <Appointment>[])
        .where((a) => a.isUpcoming(now: now) == _showUpcoming)
        .toList();
    items.sort(
      (a, b) => _showUpcoming
          ? a.startsAt.compareTo(b.startsAt)
          : b.startsAt.compareTo(a.startsAt),
    );
    return items;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // The status bar style is set for this screen only and reverts on pop.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _buildContent(),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavigation(
          currentIndex: 0,
          onTap: _onBottomNavigationTap,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('appointments-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).apptTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 35,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final data = _data;
    final items = _filtered;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_loading && !_failed && !_canWrite) const ProReadOnlyBanner(),
          _buildActionsRow(),
          const SizedBox(height: 12),
          if (_loading && data == null)
            const SkeletonList(count: 3)
          else if (_failed && data == null)
            _buildErrorState()
          else if (items.isEmpty)
            _buildEmptyState()
          else
            for (final appointment in items) ...[
              _buildAppointmentCard(appointment, data?.doctorNames),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 10),
          _buildResources(data),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context).apptListHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textTeal,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTERS + ADD
  // ============================================================

  Widget _buildActionsRow() {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Flexible(
          child: _buildFilterButton(
            key: 'appointments-tab-upcoming',
            title: l10n.apptUpcoming,
            selected: _showUpcoming,
            onTap: () => setState(() => _showUpcoming = true),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: _buildFilterButton(
            key: 'appointments-tab-past',
            title: l10n.apptPast,
            selected: !_showUpcoming,
            onTap: () => setState(() => _showUpcoming = false),
          ),
        ),
        const SizedBox(width: 8),
        const Spacer(),
        Tooltip(
          message: l10n.apptAddTitle,
          child: Semantics(
            button: true,
            label: l10n.apptAddTitle,
            excludeSemantics: true,
            child: Material(
              color: AppColors.primaryDark,
              shape: const CircleBorder(),
              child: InkWell(
                key: const Key('appointments-add'),
                customBorder: const CircleBorder(),
                onTap: _openForm,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.surface,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButton({
    required String key,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryDark : AppColors.surface,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? AppColors.primaryDark : AppColors.divider,
            ),
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? AppColors.surface : AppColors.textTeal,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // APPOINTMENT CARD
  // ============================================================

  Widget _buildAppointmentCard(
    Appointment appointment,
    Map<String, String>? doctorNames,
  ) {
    final l10n = AppLocalizations.of(context);
    final doctorName = doctorNames?[appointment.prescriberId];
    final upcoming = appointment.isUpcoming(now: _now);
    final typeLabel = AppointmentTexts.typeLabel(l10n, appointment.type);

    return Semantics(
      button: true,
      child: InkWell(
        key: Key('appointment-card-${appointment.id}'),
        borderRadius: BorderRadius.circular(13),
        onTap: () => _openForm(existing: appointment),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: upcoming
                          ? AppColors.upcomingBackground
                          : AppColors.successBackground,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.calendar_month_outlined,
                      color: upcoming ? AppColors.textTeal : AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctorName ?? typeLabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (doctorName != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            typeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textTeal,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(upcoming),
                ],
              ),
              const SizedBox(height: 11),
              Container(height: 1, color: AppColors.inputFill),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 14,
                    color: AppColors.textTeal,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatDate(appointment.startsAt),
                      style: const TextStyle(
                        color: AppColors.textTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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

  Widget _buildStatusChip(bool upcoming) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: upcoming
            ? AppColors.upcomingBackground
            : AppColors.successBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        upcoming ? l10n.apptStatusUpcoming : l10n.apptStatusPast,
        style: const TextStyle(
          color: AppColors.textTeal,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  // ============================================================
  // CLINICAL RESOURCES
  // ============================================================

  Widget _buildResources(AppointmentsSnapshot? data) {
    final l10n = AppLocalizations.of(context);
    // Counts that could not be read are not shown as 0.
    final doctorCount = data?.doctorCount;
    final openNotes = data?.openNotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.apptResources,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        _buildResourceCard(
          key: 'appointments-prescribers',
          icon: Icons.medical_services_outlined,
          title: l10n.apptMyPrescribers,
          subtitle: doctorCount == null
              ? null
              : l10n.doctorsCountOnFile(doctorCount),
          onTap: _openPrescribers,
        ),
        const SizedBox(height: 12),
        _buildResourceCard(
          key: 'appointments-questions',
          icon: Icons.description_outlined,
          title: l10n.apptQuestionsForDoctor,
          subtitle: openNotes == null
              ? l10n.apptQuestionsSubtitle
              : l10n.apptQuestionsCount(openNotes),
          onTap: _openDoctorNotes,
        ),
      ],
    );
  }

  Widget _buildResourceCard({
    required String key,
    required IconData icon,
    required String title,
    required String? subtitle,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.upcomingBackground,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: AppColors.textTeal, size: 20),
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
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textTeal,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTeal,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ERROR / EMPTY
  // ============================================================

  Widget _buildErrorState() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('appointments-error'),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppColors.fieldHint,
            size: 42,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.apptLoadFailed,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('appointments-retry'),
            onPressed: _load,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            child: Text(l10n.apptRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('appointments-empty'),
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.textTeal,
            size: 32,
          ),
          const SizedBox(height: 10),
          Text(
            _showUpcoming ? l10n.apptNoUpcoming : l10n.apptNoPast,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  Future<void> _openForm({Appointment? existing}) async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    // Adding is part of the Solo plan; opening an existing appointment is
    // always fine (its Save is checked again on the form).
    if (existing == null && !_canWrite) {
      await showProRequiredDialog(context);
      return;
    }

    final outcome = await Navigator.of(context).push<AppointmentFormOutcome>(
      MaterialPageRoute(
        builder: (_) => AddAppointmentScreen(existing: existing),
      ),
    );

    if (outcome == null || !mounted) return;

    _showMessage(_messageFor(outcome, AppLocalizations.of(context)));
    _load();
  }

  /// One message: a reminder problem comes first (the user must act on it),
  /// then "saved on this phone", then the plain result.
  String _messageFor(AppointmentFormOutcome o, AppLocalizations l10n) {
    if (o.result != AppointmentFormResult.deleted) {
      switch (o.reminders) {
        case ReminderStatus.notificationsOff:
          return l10n.apptRemindersOff;
        case ReminderStatus.failed:
          return l10n.apptRemindersFailed;
        case ReminderStatus.none:
          // Only worth saying when a reminder was wanted but is too late.
          if (o.hadReminderWish) return l10n.apptRemindersPassed;
        case ReminderStatus.set:
        case null:
          break;
      }
    }
    if (o.savedOffline) return l10n.savedQueuedNotice;
    return switch (o.result) {
      AppointmentFormResult.added => l10n.apptSaved,
      AppointmentFormResult.updated => l10n.apptUpdated,
      AppointmentFormResult.deleted => l10n.apptDeleted,
    };
  }

  void _openPrescribers() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const DoctorsScreen()));
  }

  Future<void> _openDoctorNotes() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const NotesForDoctorScreen()));
    // The number of open questions may have changed.
    if (mounted) _load();
  }

  String _formatDate(DateTime date) =>
      DateFormat.yMMMEd(AppLocalizations.of(context).localeName)
          .add_jm()
          .format(date);
}
