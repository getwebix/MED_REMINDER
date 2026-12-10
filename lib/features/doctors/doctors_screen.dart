import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/doctors/prescriber_models.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/pro_gate_widgets.dart';
import '../../widgets/skeleton.dart';
import '../meds/appointment_screen.dart';
import 'add_doctor_screen.dart';
import 'doctors_source.dart';
import '../../core/profile/profile_access.dart';

/// Doctors: the doctors on file for one profile, how to call each one, which
/// of the profile's active medicines each one prescribes, and a shortcut to
/// the appointments.
///
/// A doctor is opened to view or change (Add Doctor / Edit Doctor). Adding is
/// part of the Solo plan; when the plan does not allow it the plan dialog is
/// shown instead.
///
/// The data comes from [DoctorsSource] (Firestore unless a test gives another)
/// for ONE profile: [profileId], or the profile selected in the app. The list
/// is read when the screen opens and again after every change.
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key, this.source, this.profileId, this.openUri});

  /// Where the doctors come from (null = Firestore).
  final DoctorsSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  /// Opens a link (the phone dialer). The real launcher unless a test gives
  /// one.
  final Future<bool> Function(Uri uri)? openUri;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late final DoctorsSource _source = widget.source ?? FirebaseDoctorsSource();

  DoctorsSnapshot? _data;
  bool _loading = true;
  bool _failed = false;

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
        _data = const DoctorsSnapshot(doctors: []);
      });
      return;
    }

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final data = await _source.load(profileId);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Doctors: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  bool get _canWrite => _data?.canWrite ?? true;

  Future<void> _openForm({Prescriber? existing}) async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    // Adding is part of the Solo plan; opening an existing doctor is always
    // fine (its Save is checked again on the form).
    if (existing == null && !_canWrite) {
      await showProRequiredDialog(context);
      return;
    }

    final result = await Navigator.of(context).push<DoctorFormResult>(
      MaterialPageRoute(builder: (_) => AddDoctorScreen(existing: existing)),
    );

    if (!mounted || result == null) return;

    final l10n = AppLocalizations.of(context);
    _showMessage(switch (result) {
      DoctorFormResult.added => l10n.doctorsAdded,
      DoctorFormResult.updated => l10n.doctorsUpdated,
      DoctorFormResult.deleted => l10n.doctorsDeleted,
      DoctorFormResult.savedOffline => l10n.savedQueuedNotice,
    });
    _load();
  }

  Future<void> _call(Prescriber doctor) async {
    final l10n = AppLocalizations.of(context);
    final phone = (doctor.phone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) {
      _showMessage(l10n.pharmacyCannotOpenPhone);
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    final opener = widget.openUri;
    final ok = opener != null
        ? await opener(uri)
        : await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) _showMessage(l10n.pharmacyCannotOpenPhone);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openAppointments() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AppointmentsScreen()));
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
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
          child: Row(
            children: [
              IconButton(
                key: const Key('doctors-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).doctorsTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 20,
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_loading && !_failed && !_canWrite) const ProReadOnlyBanner(),
          _buildTopRow(data),
          const SizedBox(height: 16),
          if (_loading && data == null)
            const SkeletonList(count: 3)
          else if (_failed && data == null)
            _buildErrorState()
          else if (data != null && data.doctors.isEmpty)
            _buildEmptyState()
          else if (data != null)
            for (final doctor in data.doctors) ...[
              _buildDoctorCard(doctor, data.medicinesByDoctor),
              const SizedBox(height: 16),
            ],
          _buildUpcomingVisitsBanner(data),
          const SizedBox(height: 8),
          _buildHint(),
        ],
      ),
    );
  }

  // ============================================================
  // COUNT + ADD
  // ============================================================

  Widget _buildTopRow(DoctorsSnapshot? data) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            data == null ? '' : l10n.doctorsCountOnFile(data.doctors.length),
            key: const Key('doctors-count'),
            style: const TextStyle(
              color: AppColors.textTeal,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Semantics(
            button: true,
            child: InkWell(
              key: const Key('doctors-add'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => _openForm(),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 18, color: AppColors.surface),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.doctorsAdd,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.surface,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ERROR / EMPTY
  // ============================================================

  Widget _buildErrorState() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('doctors-error'),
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
            l10n.doctorsLoadFailed,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('doctors-retry'),
            onPressed: _load,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            child: Text(l10n.doctorsRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('doctors-empty'),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.person_off_outlined,
            color: AppColors.fieldHint,
            size: 42,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.doctorsEmptyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.doctorsEmptySubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DOCTOR CARD
  // ============================================================

  Widget _buildDoctorCard(
    Prescriber doctor,
    Map<String, List<String>>? medicinesByDoctor,
  ) {
    final l10n = AppLocalizations.of(context);
    // null = the medicines could not be read: nothing is claimed about them.
    final meds = medicinesByDoctor == null
        ? null
        : (medicinesByDoctor[doctor.id] ?? const <String>[]);
    final subtitle = (doctor.specialty ?? '').isNotEmpty
        ? doctor.specialty!
        : (doctor.clinic ?? '');
    final hasPhone = (doctor.phone ?? '').trim().isNotEmpty;

    return Semantics(
      button: true,
      child: InkWell(
        key: Key('doctor-card-${doctor.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openForm(existing: doctor),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.upcomingBackground,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        doctor.initials,
                        style: const TextStyle(
                          color: AppColors.textTeal,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textTeal,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (hasPhone)
                    IconButton(
                      key: Key('doctor-call-${doctor.id}'),
                      tooltip: l10n.doctorsCall(doctor.name),
                      onPressed: () => _call(doctor),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        backgroundColor: AppColors.upcomingBackground,
                      ),
                      icon: const Icon(
                        Icons.phone_outlined,
                        size: 20,
                        color: AppColors.textTeal,
                      ),
                    ),
                ],
              ),
              _buildLinkedMedsFooter(meds, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkedMedsFooter(List<String>? meds, AppLocalizations l10n) {
    final text = meds == null
        ? l10n.doctorsMedsLoadFailed
        : meds.isEmpty
        ? l10n.doctorsNoMedsLinked
        : meds.join(', ');
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(top: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.inputFill)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.medication_outlined,
            size: 15,
            color: AppColors.textTeal,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          if (meds != null && meds.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              l10n.doctorsMedCount(meds.length),
              style: const TextStyle(
                color: AppColors.textTeal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.fieldHint,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // UPCOMING VISITS
  // ============================================================

  Widget _buildUpcomingVisitsBanner(DoctorsSnapshot? data) {
    final l10n = AppLocalizations.of(context);
    final count = data?.upcomingAppointments;
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('doctors-view'),
        borderRadius: BorderRadius.circular(14),
        onTap: _openAppointments,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.upcomingBackground,
                AppColors.successBackground,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.textTeal.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  size: 16,
                  color: AppColors.textTeal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.doctorsUpcomingVisits,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      // Never a "0" that is only "could not be read".
                      count == null
                          ? l10n.doctorsAppointmentsUnknown
                          : l10n.doctorsAppointmentsScheduled(count),
                      key: const Key('doctors-upcoming-count'),
                      style: const TextStyle(
                        color: AppColors.textTeal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.doctorsView,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        AppLocalizations.of(context).doctorsHint,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textTeal,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
