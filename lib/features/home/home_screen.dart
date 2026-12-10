import '../settings/reminder_readiness_card.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/medicine_type.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/error_retry_view.dart';
import '../../core/services/access_guard.dart';
import '../../core/app_exception.dart';
import '../../core/queued_write.dart';
import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/members/firestore_member_repository.dart';
import '../../core/home_day.dart';
import '../../core/dose_time.dart';
import 'home_dose_filter.dart';
import 'home_summary.dart';
import '../../core/streak_history.dart';
import 'notification_sources.dart';
import 'notifications_inbox_screen.dart';
import '../../core/members/member_repository.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dose.dart' as dose_model;
import '../../repositories/auth_repository.dart';
import 'home_dose_card.dart';
import 'home_dose_source.dart';
import 'home_parts.dart';
import '../../widgets/profile_photo_picker.dart';
import '../assistant/assistant_gate.dart';
import '../doctors/doctors_screen.dart';
import '../meds/add_medication_screen.dart';
import '../meds/meds_screen.dart';
import '../../features/profile/profiles_screen.dart';
import 'home_data.dart';
import 'streaks_stats_screen.dart';
import 'vitals_list_screen.dart';
import '../meds/missed_dose_reason_sheet.dart';
import '../../core/profile/profile_access.dart';

/// The Home tab: the profile and family bar, today's progress, quick links, and
/// today's doses with Taken / Skip / Snooze.
///
/// Today's doses are a live Firestore stream of the selected profile (cut at
/// midnight in the profile's own time zone); every action is written through
/// [HomeDoseSource], so Firestore (and any caregiver's phone) is the one source
/// of truth. Offline, a write is queued by Firestore and the screen says so.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.doseSource,
    this.uidProvider,
    this.memberRepository,
  });

  /// Test seams (null = Firestore and the signed-in user).
  final HomeDoseSource? doseSource;
  final String? Function()? uidProvider;
  final MemberRepository? memberRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  /// How long Snooze (the card button and the sheet) postpones a reminder.
  static const int _snoozeMinutes = 10;

  HomeFilter _filter = HomeFilter.all;

  late final HomeDoseSource _dose =
      widget.doseSource ?? HomeDoseSource.firestore();
  String? get _uid =>
      (widget.uidProvider ?? () => AuthRepository.instance.currentUid)();

  late final MemberRepository _memberRepository =
      widget.memberRepository ?? FirestoreMemberRepository();

  StreamSubscription<List<MemberProfile>>? _membersSubscription;
  StreamSubscription<List<dose_model.Dose>>? _dosesSubscription;
  StreamSubscription<Map<String, MedicineType>>? _typesSubscription;

  /// The kind of each medicine, for the picture on a dose card.
  Map<String, MedicineType> _medicineTypes = const {};

  List<MemberProfile> _members = [];
  String? _selectedMemberId;
  bool _membersLoading = true;
  bool _didResolveInitialMember = false;

  // ============ DOSES ============
  List<dose_model.Dose> _doses = [];

  /// Real streak of the selected profile; null until known (the header shows
  /// nothing rather than a made-up number).
  int? _streak;
  int _streakTakenSeen = -1;

  /// The past days of the selected profile, read once (see [StreakHistory]).
  StreakHistory? _history;
  bool _dosesLoading = true;
  Object? _dosesError;
  Timer? _dosesSlowTimer;

  /// The day the list shows (in the profile's zone), the timer that re-reads
  /// it when the day ends, and a once-a-minute tick so a dose that has just
  /// become late looks late without waiting for new data.
  HomeDay? _day;
  Timer? _dayTimer;
  Timer? _lateTick;
  int _subscribeGeneration = 0;

  // ============ DERIVED FROM THE DOSE LIST ============
  //
  // Computed ONCE when the list (or the filter) changes, not on every rebuild.

  /// The long date in the header, formatted once per day and language.
  String _dateLabelKey = '';
  String _dateLabel = '';

  HomeSummary _summary = HomeSummary.empty;
  List<dose_model.Dose> _visible = const [];

  void _recompute() {
    _summary = HomeSummary.of(_doses);
    _visible = HomeDoseFilter.apply(_doses, _filter);
  }

  // ============ SELECTED MEMBER ============

  MemberProfile? get _selectedMember {
    final selectedId = _selectedMemberId;
    if (selectedId == null) return null;
    for (final member in _members) {
      if (member.id == selectedId) return member;
    }
    return null;
  }

  String get _selectedMemberName {
    return _selectedMember?.displayName ??
        ProfileController.instance.displayName;
  }

  String? get _selectedMemberImagePath {
    final selected = _selectedMember;
    if (selected == null) {
      return ProfileController.instance.profileImagePath;
    }
    if (ProfileController.instance.memberId == selected.id) {
      return ProfileController.instance.profileImagePath ??
          selected.profileImagePath;
    }
    return selected.profileImagePath;
  }

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ProfileController.instance.addListener(_handleProfileChanged);
    ProfileAccessController.instance.addListener(_onAccessChanged);
    _initializeMembers();
    _subscribeDoses();
    _lateTick = Timer.periodic(const Duration(minutes: 1), (_) {
      _refreshLateCount();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back after the phone slept past midnight: today is a different day.
    if (state != AppLifecycleState.resumed) return;
    final day = _day;
    if (day != null && !DateTime.now().toUtc().isBefore(day.endUtc)) {
      _subscribeDoses();
    } else {
      _refreshLateCount();
    }
  }

  /// Time alone can make a dose late. Rebuild only when the numbers changed.
  void _refreshLateCount() {
    if (!mounted) return;
    final next = HomeSummary.of(_doses);
    if (next != _summary) setState(() => _summary = next);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ProfileController.instance.removeListener(_handleProfileChanged);
    ProfileAccessController.instance.removeListener(_onAccessChanged);
    _dayTimer?.cancel();
    _lateTick?.cancel();
    _membersSubscription?.cancel();
    _dosesSubscription?.cancel();
    _typesSubscription?.cancel();
    _dosesSlowTimer?.cancel();
    super.dispose();
  }

  void _handleProfileChanged() {
    final controllerMemberId = ProfileController.instance.memberId;
    if (controllerMemberId == null || controllerMemberId == _selectedMemberId) {
      return;
    }
    for (final member in _members) {
      if (member.id == controllerMemberId) {
        setState(() {
          _selectedMemberId = member.id;
        });
        _subscribeDoses();
        return;
      }
    }
    // A profile that is not in the member bar (for example the app switched
    // to the user's own profile after access to another one was removed):
    // the list must still follow it.
    _subscribeDoses();
  }

  // ============================================================
  // DOSES STREAM (Firestore)
  // ============================================================

  void _subscribeDoses() {
    _dosesSubscription?.cancel();

    final memberId = ProfileController.instance.memberId;
    if (memberId == null || memberId.isEmpty) {
      setState(() {
        _doses = [];
        _recompute();
        _history = null;
        _dosesLoading = false;
        _streak = null;
      });
      return;
    }
    _streakTakenSeen = -1;
    _subscribeMedicineTypes(memberId);

    setState(() {
      _dosesLoading = true;
      _dosesError = null;
    });

    // Offline with nothing cached, Firestore never answers. After a while
    // show "no connection" with Try again instead of a spinner for ever; the
    // list still appears by itself if the answer comes later.
    _dosesSlowTimer?.cancel();
    _dosesSlowTimer = Timer(const Duration(seconds: 8), () {
      if (!mounted || !_dosesLoading) return;
      setState(() {
        _dosesLoading = false;
        _dosesError = const AppException.network('no answer');
      });
    });

    final generation = ++_subscribeGeneration;
    unawaited(_attachDoseStream(memberId, generation));
  }

  /// Listens to the kinds of medicine so the dose cards can show their
  /// picture. If it fails the cards simply keep their plain icon.
  void _subscribeMedicineTypes(String memberId) {
    _typesSubscription?.cancel();
    _medicineTypes = const {};
    _typesSubscription = _dose
        .watchMedicineTypes(memberId)
        .listen(
          (types) {
            if (mounted) setState(() => _medicineTypes = types);
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Home medicine types failed: $error');
          },
        );
  }

  /// Reads the profile's zone, cuts "today" there, listens to that day and
  /// sets a timer for when it ends.
  Future<void> _attachDoseStream(String memberId, int generation) async {
    final zone = await _dose.zoneOf(memberId);
    if (!mounted || generation != _subscribeGeneration) return;

    final day = HomeDay.of(zone);
    _day = day;
    _history = StreakHistoryRegistry.instance.forProfile(
      memberId,
      zone,
      (start, end) => _dose.getDosesBetween(memberId, start, end),
    );
    _dayTimer?.cancel();
    _dayTimer = Timer(day.untilEnd(), () {
      if (mounted) _subscribeDoses();
    });

    _dosesSubscription = _dose
        .watchDoses(memberId, day.startUtc, day.endUtc)
        .listen(
          (doses) {
            if (!mounted || generation != _subscribeGeneration) return;
            _dosesSlowTimer?.cancel();
            setState(() {
              _doses = doses;
              _recompute();
              _dosesLoading = false;
              _dosesError = null;
            });
            _refreshStreakIfNeeded(memberId, doses);
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Home dose stream failed: $error');
            AccessGuard.reportIfDenied(error);
            if (!mounted || generation != _subscribeGeneration) return;
            setState(() {
              _dosesLoading = false;
              _dosesError = error;
            });
          },
        );
  }

  /// The streak only changes when a dose is taken, missed or skipped. The past
  /// days are read once and kept ([StreakHistory]); today's doses are the ones
  /// already on screen, so a change costs no Firestore read.
  void _refreshStreakIfNeeded(String memberId, List<dose_model.Dose> today) {
    final decided = today
        .where(
          (d) =>
              d.status == dose_model.DoseStatus.taken ||
              d.status == dose_model.DoseStatus.skipped ||
              d.status == dose_model.DoseStatus.missed,
        )
        .length;
    if (decided == _streakTakenSeen) return;
    _streakTakenSeen = decided;
    unawaited(_loadStreak(memberId, today));
  }

  Future<void> _loadStreak(String memberId, List<dose_model.Dose> today) async {
    final history = _history;
    if (history == null) return;
    try {
      final days = await history.current(today);
      if (!mounted ||
          !identical(history, _history) ||
          ProfileController.instance.memberId != memberId) {
        return;
      }
      setState(() => _streak = days);
    } catch (e) {
      debugPrint('Home streak failed: $e');
    }
  }

  // ============================================================
  // MEMBER INITIALIZATION
  // ============================================================

  Future<void> _initializeMembers() async {
    try {
      await _memberRepository.seedInitialMembersIfNeeded();
      if (!mounted) return;

      _membersSubscription = _memberRepository.watchActiveMembers().listen(
        (members) {
          if (!mounted) return;
          _handleMembersUpdate(members);
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Home member stream failed: $error');
          if (!mounted) return;
          setState(() {
            _membersLoading = false;
          });
        },
      );
    } catch (error) {
      debugPrint('Home member initialization failed: $error');
      if (!mounted) return;
      setState(() {
        _membersLoading = false;
      });
    }
  }

  void _handleMembersUpdate(List<MemberProfile> members) {
    final profileController = ProfileController.instance;
    MemberProfile? memberToSelect;

    if (!_didResolveInitialMember) {
      final persistedMemberId = profileController.memberId;
      if (persistedMemberId != null) {
        for (final member in members) {
          if (member.id == persistedMemberId) {
            memberToSelect = member;
            break;
          }
        }
      }
    }

    final currentSelectedId = _selectedMemberId;
    if (memberToSelect == null && currentSelectedId != null) {
      for (final member in members) {
        if (member.id == currentSelectedId) {
          memberToSelect = member;
          break;
        }
      }
    }

    if (memberToSelect == null) {
      final controllerMemberId = profileController.memberId;
      if (controllerMemberId != null) {
        for (final member in members) {
          if (member.id == controllerMemberId) {
            memberToSelect = member;
            break;
          }
        }
      }
    }

    // The list is the person's real profiles, so a remembered selection that
    // is not in it is stale (an old made-up "local_mom", or access that was
    // removed): fall back to the first one, which is their own profile.
    memberToSelect ??= members.isNotEmpty ? members.first : null;
    setState(() {
      _members = members;
      _selectedMemberId = memberToSelect?.id;
      _membersLoading = false;
      _didResolveInitialMember = true;
    });

    if (memberToSelect != null) {
      _syncSelectedProfile(memberToSelect);
    }
  }

  Future<void> _syncSelectedProfile(MemberProfile member) async {
    if (ProfileController.instance.memberId == member.id) return;
    await ProfileController.instance.selectProfile(
      memberId: member.id,
      displayName: member.displayName,
      profileImagePath: member.profileImagePath,
    );
  }

  // ============================================================
  // DOSE ACTIONS
  // ============================================================

  /// Runs a dose write without hanging offline. Shows the message when the
  /// server confirmed it, or the message plus "saved on this phone" when the
  /// write is queued; a real error shows the matching error text.
  Future<void> _doseWrite(
    Future<void> Function() write,
    String Function(AppLocalizations l10n) message,
  ) async {
    try {
      final outcome = await queuedWrite(write);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final text = outcome == SaveOutcome.queued
          ? '${message(l10n)}\n${l10n.savedQueuedNotice}'
          : message(l10n);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    } catch (e) {
      AccessGuard.reportIfDenied(e);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppErrorText.of(l10n, e))));
    }
  }

  Future<void> _markTaken(dose_model.Dose dose) async {
    if (!accessAllows(context, (a) => a.canLogDoses)) return;
    final memberId = ProfileController.instance.memberId;
    if (memberId == null) return;
    final userId = _uid ?? 'unknown';
    await _doseWrite(
      () => _dose.logDose(
        profileId: memberId,
        doseId: dose.id,
        status: dose_model.DoseStatus.taken,
        loggedBy: userId,
      ),
      (l10n) => l10n.homeMarkedTaken(dose.medName),
    );
  }

  Future<void> _markUntaken(dose_model.Dose dose) async {
    final memberId = ProfileController.instance.memberId;
    if (memberId == null) return;
    await _doseWrite(
      () => _dose.undoDose(profileId: memberId, doseId: dose.id),
      (l10n) => l10n.homeMarkedUntaken(dose.medName),
    );
  }

  Future<void> _confirmSkipFromSheet(dose_model.Dose dose) async {
    final timeLabel = formatDoseTime(context, dose.scheduledAt);

    final choice = await MissedDoseReasonSheet.show(
      context,
      medName: dose.medName,
      scheduledTimeLabel: timeLabel,
    );
    // Sheet closed without choosing: the dose is NOT skipped.
    if (choice == null || !mounted) return;
    await _skipDose(dose, reason: choice.reason);
  }

  Future<void> _skipDose(dose_model.Dose dose, {String? reason}) async {
    if (!accessAllows(context, (a) => a.canLogDoses)) return;
    final memberId = ProfileController.instance.memberId;
    if (memberId == null) return;
    final userId = _uid ?? 'unknown';
    await _doseWrite(
      () => _dose.logDose(
        profileId: memberId,
        doseId: dose.id,
        status: dose_model.DoseStatus.skipped,
        loggedBy: userId,
        reasonText: reason,
      ),
      (l10n) => reason == null
          ? l10n.homeSkipped(dose.medName)
          : l10n.homeSkippedReason(dose.medName, reason),
    );
  }

  Future<void> _snoozeDose(dose_model.Dose dose, int minutes) async {
    if (!accessAllows(context, (a) => a.canLogDoses)) return;
    final memberId = ProfileController.instance.memberId;
    if (memberId == null) return;
    await _doseWrite(
      () => _dose.snoozeDose(
        profileId: memberId,
        doseId: dose.id,
        snoozeDuration: Duration(minutes: minutes),
      ),
      (l10n) => l10n.homeSnoozed(dose.medName, minutes),
    );
  }

  /// The sheet of a dose card tap: Taken / Skip / Snooze / Undo, whichever
  /// applies to the dose's state.
  void _showDoseActions(dose_model.Dose dose) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dose.medName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dose.doseLabel ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                if ((dose.isPending || dose.isSnoozed || dose.isMissed) &&
                    ProfileAccessController.instance.value.canLogDoses) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _markTaken(dose);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.homeSheetMarkTaken),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.formAccent,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmSkipFromSheet(dose);
                    },
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(l10n.homeActionSkip),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.formAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (dose.isPending &&
                    ProfileAccessController.instance.value.canLogDoses) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _snoozeDose(dose, _snoozeMinutes);
                    },
                    icon: const Icon(Icons.snooze_rounded),
                    label: Text(l10n.homeSheetSnooze(_snoozeMinutes)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.formAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (dose.canUndo()) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _markUntaken(dose);
                    },
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(l10n.homeSheetUndo),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  /// The + button: add a medicine to the profile Home is showing (it used to
  /// open the Meds list, one more tap away). Without a profile, the Meds screen
  /// opens and explains.
  // A viewer / caregiver right changed: show or hide the dose buttons.
  void _onAccessChanged() {
    if (mounted) setState(() {});
  }

  void _addMedicine() {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    final memberId = ProfileController.instance.memberId;
    if (memberId == null || memberId.isEmpty) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const MedsScreen()));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(profileId: memberId),
      ),
    );
  }

  /// The bell: the Notifications screen of the profile Home is showing.
  void _openNotifications() {
    final profileId = ProfileController.instance.memberId;
    if (profileId == null || profileId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsInboxScreen(
          profileId: profileId,
          sources: NotificationSources.firestore(doseSource: _dose),
        ),
      ),
    );
  }

  void _openStreaksStats() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StreaksStatsScreen(
          userName: _selectedMemberName,
          profileId: ProfileController.instance.memberId,
          doseSource: _dose,
        ),
      ),
    );
  }

  void _openVitals() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VitalsListScreen(
          userName: _selectedMemberName,
          profileImagePath: _selectedMemberImagePath,
        ),
      ),
    );
  }

  void _openDoctors() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const DoctorsScreen()));
  }

  void _openProfiles() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ProfilesScreen()));
  }

  void _openAssistant() {
    openAssistant(context);
  }

  // ============================================================
  // FAMILY MEMBER SWITCH
  // ============================================================

  Future<void> _switchMember(MemberProfile member) async {
    if (member.id == _selectedMemberId) return;
    setState(() {
      _selectedMemberId = member.id;
    });
    await _syncSelectedProfile(member);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).homeSwitchedMember(member.displayName),
          ),
        ),
      );
  }

  // ============================================================
  // PROFILE PHOTO
  // ============================================================

  Future<void> _openProfilePhotoPicker() async {
    final selected = _selectedMember;
    if (selected == null) return;
    await showProfilePhotoPicker(context);
    if (!mounted) return;
    final controller = ProfileController.instance;
    if (controller.memberId != selected.id) return;
    await _memberRepository.saveMember(
      selected.copyWith(
        profileImagePath: controller.profileImagePath,
        removeProfileImage: controller.profileImagePath == null,
        updatedAt: DateTime.now(),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final greeting = switch (HomeData.greetingBucket()) {
      'morning' => l10n.homeGreetingMorning,
      'afternoon' => l10n.homeGreetingAfternoon,
      _ => l10n.homeGreetingEvening,
    };

    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month}-${now.day}-${Localizations.localeOf(context)}';
    if (dateKey != _dateLabelKey) {
      _dateLabelKey = dateKey;
      _dateLabel = MaterialLocalizations.of(context).formatFullDate(now);
    }
    final dateLabel = _dateLabel;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          HomeHeader(
            greeting: greeting,
            dateLabel: dateLabel,
            streakDays: _streak,
            selectedMemberImagePath: _selectedMemberImagePath,
            selectedMemberName: accountNameFor(_selectedMemberName),
            selectedMemberId: _selectedMemberId,
            members: _members,
            membersLoading: _membersLoading,
            onMemberTap: _switchMember,
            onStreakTap: _openStreaksStats,
            onProfilePhotoTap: _openProfilePhotoPicker,
            onAddMemberTap: _openProfiles,
            onNotificationsTap: _openNotifications,
            hasAlert: _summary.missed > 0,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: _buildHomeContent(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: MediaQuery.sizeOf(context).width > 480
              ? (MediaQuery.sizeOf(context).width - 480) / 2 + 16
              : 0,
        ),
        child: AccessGate(
          allow: (a) => a.canEditMedications,
          child: FloatingActionButton(
            heroTag: null,
            tooltip: AppLocalizations.of(context).addMedTitle,
            onPressed: _addMedicine,
            backgroundColor: AppColors.formAccent,
            foregroundColor: AppColors.surface,
            elevation: 5,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, size: 27),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HOME CONTENT
  // ============================================================

  Widget _buildHomeContent() {
    final l10n = AppLocalizations.of(context);

    String filterLabel(HomeFilter f) {
      return switch (f) {
        HomeFilter.pending => l10n.homeFilterPending,
        HomeFilter.taken => l10n.homeFilterTaken,
        HomeFilter.all => l10n.homeFilterAll,
      };
    }

    // A scroll view of slivers: the doses are built as they come into view
    // (a profile with many doses does not build them all), each card keeps its
    // identity by the dose id.
    final visible = _visible;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Reminders blocked or at risk (notifications, exact alarms, battery
                // saving): asks for the permission from inside the app.
                const ReminderReadinessCard(autoPrompt: true),
                HomeProgressCard(
                  progress: _summary.progress,
                  taken: _summary.taken,
                  pending: _summary.pending,
                  missed: _summary.missed,
                ),
                const SizedBox(height: 16),
                HomeQuickAccess(
                  onVitalsTap: _openVitals,
                  onDoctorsTap: _openDoctors,
                  onAssistantTap: _openAssistant,
                  onProfilesTap: _openProfiles,
                ),
                const SizedBox(height: 16),
                // On a narrow screen or in a long language the filters drop
                // under the title instead of overflowing.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.homeTodaySchedule,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.formAccent,
                      ),
                    ),
                    Wrap(
                      spacing: 5,
                      children: [
                        for (final filter in HomeFilter.values)
                          HomeFilterChip(
                            label: filterLabel(filter),
                            isSelected: filter == _filter,
                            onTap: () {
                              setState(() {
                                _filter = filter;
                                _visible = HomeDoseFilter.apply(_doses, filter);
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (_dosesLoading)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 90),
            sliver: SliverToBoxAdapter(child: SkeletonList(count: 3)),
          )
        else if (_dosesError != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: ErrorRetryView(
                  error: AppException.fromAny(_dosesError!),
                  retryKey: const Key('home-doses-retry'),
                  onRetry: _subscribeDoses,
                ),
              ),
            ),
          )
        else if (visible.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            sliver: SliverToBoxAdapter(child: _buildEmptyDoses()),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            sliver: SliverList.builder(
              itemCount: visible.length,
              findChildIndexCallback: (key) {
                if (key is! ValueKey<String>) return null;
                final i = visible.indexWhere((d) => d.id == key.value);
                return i < 0 ? null : i;
              },
              itemBuilder: (context, i) {
                final dose = visible[i];
                return Padding(
                  key: ValueKey<String>(dose.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HomeDoseCard(
                    dose: dose,
                    canAct: ProfileAccessController.instance.value.canLogDoses,
                    type: _medicineTypes[dose.medicationId],
                    onTaken: () => _markTaken(dose),
                    onSkip: (reason) => _skipDose(dose, reason: reason),
                    onSnooze: () => _snoozeDose(dose, _snoozeMinutes),
                    onCardTap: () => _showDoseActions(dose),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyDoses() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          const Icon(
            Icons.event_available,
            size: 48,
            color: AppColors.fieldHint,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).homeTodaySchedule,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).homeNoDosesToday,
            style: const TextStyle(fontSize: 12, color: AppColors.fieldHint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
