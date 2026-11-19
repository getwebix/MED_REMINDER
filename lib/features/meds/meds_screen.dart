import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/services/access_guard.dart';
import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/dose_time.dart';
import '../../core/medicine_type.dart';
import '../../core/queued_write.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/medication.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/app_avatar.dart';
import 'add_medication_screen.dart';
import 'allergies_screen.dart';
import 'inventory_data.dart';
import 'inventory_screen.dart';
import 'inventory_source.dart';
import 'med_card_info.dart';
import 'medication_detail_screen.dart';
import 'meds_list_filter.dart';
import 'meds_source.dart';
import 'schedule_label.dart';
import '../../core/notification_feed.dart';
import '../home/notifications_inbox_screen.dart';
import 'pharmacy_info_screen.dart';
import 'side_effects_screen.dart';

/// ============================================================
/// MEDS: the person's medications.
///
/// Reads the medications of the selected profile live through a
/// [MedsSource] (Firestore unless a test gives another). The profile comes
/// from [ProfileController]; the list is read again only when the selected
/// profile CHANGES. Header, search, four manage tiles (Inventory / Allergies /
/// Side Effects / Pharmacy), Active / Archived tabs, and cards that can be
/// swiped to discontinue.
/// ============================================================

/// The pictures of the four tools under the search box.
abstract final class MedsToolAssets {
  static const inventory = 'assets/images/inventory.png';
  static const allergies = 'assets/images/allergys.png';
  static const sideEffects = 'assets/images/side_effects.png';
  static const pharmacy = 'assets/images/pharmacy.png';

  static const all = [inventory, allergies, sideEffects, pharmacy];
}

class MedsScreen extends StatefulWidget {
  const MedsScreen({
    super.key,
    this.source,
    this.inventorySource,
    this.profileId,
    this.clock,
  });

  /// Where the medications come from (Firestore unless a test gives another).
  final MedsSource? source;

  /// Where the stock (days of supply, low stock) comes from.
  final InventorySource? inventorySource;

  /// The current time (tests give a fixed one; null = the real clock).
  final DateTime Function()? clock;

  /// The profile to show. Null = the selected profile (follows a change of
  /// profile); a value fixes the screen to that profile.
  final String? profileId;

  @override
  State<MedsScreen> createState() => _MedsScreenState();
}

class _MedsScreenState extends State<MedsScreen> {
  final _searchController = TextEditingController();

  late final MedsSource _source = widget.source ?? FirebaseMedsSource();
  late final InventorySource _inventorySource =
      widget.inventorySource ?? FirebaseInventorySource();

  /// The profile the lists below belong to.
  String? _profileId;

  List<Medication> _activeMedications = [];
  List<Medication> _archivedMedications = [];
  bool _medicationsLoading = true;

  /// Set when the profile or the medication list could not be read.
  Object? _loadError;

  StreamSubscription<List<Medication>>? _activeSubscription;
  StreamSubscription<List<Medication>>? _archivedSubscription;
  StreamSubscription<List<InventoryItem>>? _stockSubscription;

  /// The stock of each medicine (by id) and the profile's time zone: what
  /// "days left" and "next dose" are worked out from.
  Map<String, InventoryItem> _stock = const {};
  tz.Location? _zone;

  /// What each ACTIVE card shows, worked out once per change (not per frame).
  Map<String, MedCardInfo> _infos = const {};

  /// The time those were worked out for (the cards say "today" / "tomorrow"
  /// relative to it).
  DateTime _asOf = DateTime.now();

  /// "Next dose" moves on with the clock: refreshed every minute.
  Timer? _clock;

  bool _showArchived = false;

  String? get _currentProfileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  @override
  void initState() {
    super.initState();
    if (widget.profileId == null) {
      ProfileController.instance.addListener(_handleProfileChanged);
    }
    _subscribe();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(_recompute);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    ProfileController.instance.removeListener(_handleProfileChanged);
    _activeSubscription?.cancel();
    _archivedSubscription?.cancel();
    _stockSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// The controller also notifies for a new name or picture: only a different
  /// profile needs the lists read again.
  void _handleProfileChanged() {
    if (_currentProfileId != _profileId) {
      _subscribe();
    } else if (mounted) {
      // Same profile, new name or picture: only the header needs to redraw.
      setState(() {});
    }
  }

  // ============================================================
  // MEDICATION STREAMS
  // ============================================================

  void _subscribe() {
    _activeSubscription?.cancel();
    _archivedSubscription?.cancel();
    _stockSubscription?.cancel();

    final profileId = _currentProfileId;
    _profileId = profileId;

    if (profileId == null || profileId.isEmpty) {
      // Signed in people always have a profile; without one there is nothing
      // to show and "Try again" reads the selected profile once more.
      setState(() {
        _activeMedications = [];
        _archivedMedications = [];
        _stock = const {};
        _infos = const {};
        _medicationsLoading = false;
        _loadError = const AppException(
          type: AppExceptionType.unknown,
          message: 'No profile selected',
        );
      });
      return;
    }

    setState(() {
      _activeMedications = [];
      _archivedMedications = [];
      _stock = const {};
      _zone = null;
      _infos = const {};
      _medicationsLoading = true;
      _loadError = null;
    });

    // The profile's zone (for "next dose") and its stock (for days left and
    // low stock). Both are extras: if either fails the cards simply leave
    // that line out.
    _source.zoneOf(profileId).then((zone) {
      if (!mounted || _profileId != profileId) return;
      setState(() {
        _zone = zone;
        _recompute();
      });
    }, onError: (Object _) {});

    _stockSubscription = _inventorySource.watch(profileId).listen((items) {
      if (!mounted) return;
      setState(() {
        _stock = {for (final i in items) i.medicationId: i};
        _recompute();
      });
    }, onError: (Object _, StackTrace _) {});

    _activeSubscription = _source
        .watchActive(profileId)
        .listen(
          (medications) {
            if (!mounted) return;
            setState(() {
              _activeMedications = medications;
              _medicationsLoading = false;
              _loadError = null;
              _recompute();
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Active medications stream failed: $error');
            AccessGuard.reportIfDenied(error);
            if (!mounted) return;
            setState(() {
              _medicationsLoading = false;
              // Keep showing the last list when we have one.
              if (_activeMedications.isEmpty) _loadError = error;
            });
          },
        );

    // The archived list is a bonus: if it fails the active list still works.
    _archivedSubscription = _source
        .watchArchived(profileId)
        .listen(
          (medications) {
            if (!mounted) return;
            setState(() => _archivedMedications = medications);
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Archived medications stream failed: $error');
          },
        );
  }

  // ============================================================
  // PRESENTATION MAPPING
  // ============================================================

  /// Works out what each active card shows (next dose, days left, course).
  void _recompute() {
    final zone = _zone;
    final now = (widget.clock ?? DateTime.now)();
    _asOf = now;
    _infos = {
      for (final m in _activeMedications)
        m.id: zone == null
            ? MedCardInfo(stock: _stock[m.id])
            : MedCardInfo.build(
                medication: m,
                stock: _stock[m.id],
                zone: zone,
                now: now,
              ),
    };
  }

  _MedicinePresentation _toPresentation(Medication medication) {
    return _MedicinePresentation(
      id: medication.id,
      name: medication.name,
      dose: medication.strength ?? '',
      type: medicineTypeFromForm(medication.form),
      frequency: ScheduleLabel.of(
        AppLocalizations.of(context),
        medication.schedule,
      ),
      // Archived medicines are not taken any more: no next dose, no supply.
      asOf: _asOf,
      info: _showArchived
          ? const MedCardInfo()
          : (_infos[medication.id] ??
                MedCardInfo(stock: _stock[medication.id])),
      isArchived: _showArchived,
    );
  }

  List<Medication> get _sourceMedications =>
      _showArchived ? _archivedMedications : _activeMedications;

  bool get _hasSearch =>
      MedsListFilter.words(_searchController.text).isNotEmpty;

  List<_MedicinePresentation> get _filteredMeds {
    final source = _showArchived ? _archivedMedications : _activeMedications;
    return MedsListFilter.apply(
      source,
      _searchController.text,
    ).map(_toPresentation).toList();
  }

  /// How many active medicines are known to be running low (from the stock).
  int get _lowStockCount =>
      _activeMedications.where((m) => _infos[m.id]?.isLowStock ?? false).length;

  // ============================================================
  // ACTIONS
  // ============================================================

  void _openNotifications() {
    final id = _profileId;
    if (id == null || id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsInboxScreen(
          profileId: id,
          initial: _lowStockCount > 0
              ? FeedCategory.medicine
              : FeedCategory.app,
        ),
      ),
    );
  }

  void _addMedicine() {
    final memberId = _profileId;
    if (memberId == null || memberId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).medsNoProfile),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(profileId: memberId),
      ),
    );
  }

  Future<void> _openMedicine(_MedicinePresentation med) async {
    final memberId = _profileId;
    if (memberId == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            MedicationDetailScreen(profileId: memberId, medicationId: med.id),
      ),
    );
  }

  Future<void> _discontinueMedicine(_MedicinePresentation med) async {
    final memberId = _profileId;
    if (memberId == null || memberId.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.medsDiscontinueTitle(med.name)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.medsDiscontinueBody),
              const SizedBox(height: 16),
              TextField(
                key: const Key('discontinue-reason'),
                controller: reason,
                maxLines: 2,
                maxLength: 200,
                decoration: InputDecoration(
                  labelText: l10n.medsDiscontinueReasonLabel,
                  hintText: l10n.medsDiscontinueReasonHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('discontinue-cancel'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('discontinue-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.medsDiscontinue),
          ),
        ],
      ),
    );
    // Not disposed here: the dialog is still animating out and would read it.
    final text = reason.text.trim();
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final outcome = await queuedWrite(
        () => _source.archive(
          profileId: memberId,
          medicationId: med.id,
          reason: text.isEmpty ? 'Discontinued by user' : text,
        ),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            outcome == SaveOutcome.queued
                ? l10n.savedQueuedNotice
                : l10n.medsMovedToArchived(med.name),
          ),
        ),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppErrorText.of(l10n, e)),
          backgroundColor: AppColors.error,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.medsDiscontinueError),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _openInventory() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const InventoryScreen()));
  }

  void _openAllergies() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AllergiesScreen()));
  }

  void _openSideEffects() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SideEffectsScreen()));
  }

  void _openPharmacy() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PharmacyInfoScreen()));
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
          Expanded(
            // Top, not centre: with a short list a centred column left a big
            // empty gap between the header and the search box.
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
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: MediaQuery.sizeOf(context).width > 480
              ? (MediaQuery.sizeOf(context).width - 480) / 2 + 16
              : 0,
        ),
        child: FloatingActionButton(
          heroTag: null,
          tooltip: AppLocalizations.of(context).addMedTitle,
          onPressed: _addMedicine,
          backgroundColor: AppColors.formAccent,
          foregroundColor: AppColors.surface,
          elevation: 7,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 28),
        ),
      ),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent() {
    final l10n = AppLocalizations.of(context);
    final items = _filteredMeds;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 95),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearch(),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Flexible: long translations or big text wrap, not overflow.
              Flexible(
                child: Text(
                  l10n.medsManageHeader,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.medsQuickTools,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Expanded(
                child: _ManageTile(
                  imageAsset: MedsToolAssets.inventory,
                  pictureSize: 54,
                  fallbackIcon: Icons.inventory_2_outlined,
                  label: l10n.medsInventory,
                  badge: _lowStockCount > 0
                      ? l10n.medsLowBadge(_lowStockCount)
                      : null,
                  onTap: _openInventory,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _ManageTile(
                  imageAsset: MedsToolAssets.allergies,
                  pictureSize: 54,
                  fallbackIcon: Icons.shield_outlined,
                  label: l10n.medsAllergies,
                  onTap: _openAllergies,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _ManageTile(
                  imageAsset: MedsToolAssets.sideEffects,
                  fallbackIcon: Icons.assignment_outlined,
                  label: l10n.medsSideEffects,
                  onTap: _openSideEffects,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _ManageTile(
                  imageAsset: MedsToolAssets.pharmacy,
                  fallbackIcon: Icons.local_pharmacy_outlined,
                  label: l10n.medsPharmacy,
                  onTap: _openPharmacy,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildTabs(),

          const SizedBox(height: 16),

          if (_medicationsLoading)
            _buildLoadingState()
          else if (_loadError != null)
            SizedBox(
              height: 240,
              child: ErrorRetryView(
                error: AppException.fromAny(_loadError!),
                retryKey: const Key('meds-retry'),
                onRetry: _subscribe,
              ),
            )
          else if (items.isEmpty)
            _buildEmptyState()
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _showArchived
                    ? _MedicineCard(
                        medicine: item,
                        onTap: () => _openMedicine(item),
                      )
                    : _SwipeMedicineCard(
                        medicine: item,
                        onTap: () => _openMedicine(item),
                        onDiscontinue: () => _discontinueMedicine(item),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // DARK HEADER
  // ============================================================

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.medsTitle,
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Tooltip(
                    message: l10n.inboxBellLabel,
                    child: InkResponse(
                      key: const Key('meds-bell'),
                      onTap: _openNotifications,
                      radius: 24,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.surface,
                              size: 24,
                            ),
                            if (_lowStockCount > 0)
                              Positioned(
                                top: 1,
                                right: 1,
                                child: Container(
                                  key: const Key('meds-bell-dot'),
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.notificationDot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  const AppAvatarPlaceholder(),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.medsMemberMedications(
                            ProfileController.instance.displayName,
                          ),
                          style: const TextStyle(
                            color: AppColors.surface,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.medsActiveCount(_activeMedications.length),
                          style: const TextStyle(
                            color: AppColors.headerSubtext,
                            fontSize: 11,
                          ),
                        ),
                      ],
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

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearch() {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.formAccent),
      ),
      child: Row(
        children: [
          const SizedBox(width: 15),
          const Icon(
            Icons.search_rounded,
            color: AppColors.formAccent,
            size: 23,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: l10n.medsSearchHint,
                hintStyle: const TextStyle(
                  color: AppColors.searchHint,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              key: const Key('meds-search-clear'),
              tooltip: l10n.medsClearSearch,
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.formAccent,
              ),
            )
          else
            const SizedBox(width: 15),
        ],
      ),
    );
  }

  // ============================================================
  // TABS
  // ============================================================

  Widget _buildTabs() {
    final l10n = AppLocalizations.of(context);
    // Wrap, not Row: on a small phone or with big text the second tab goes on
    // to the next line instead of overflowing.
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _TabButton(
          label: l10n.medsTabActive(_activeMedications.length),
          selected: !_showArchived,
          onTap: () {
            setState(() {
              _showArchived = false;
            });
          },
        ),
        _TabButton(
          label: l10n.medsTabArchived(_archivedMedications.length),
          selected: _showArchived,
          onTap: () {
            setState(() {
              _showArchived = true;
            });
          },
        ),
      ],
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoadingState() {
    return const SkeletonList(count: 3);
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 200,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.medication_outlined,
            color: AppColors.fieldHint,
            size: 45,
          ),
          const SizedBox(height: 10),
          Text(
            _hasSearch && _sourceMedications.isNotEmpty
                ? l10n.medsNoMatches
                : _showArchived
                ? l10n.medsEmptyArchived
                : l10n.medsEmpty,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEDICINE PRESENTATION
//
// Turns a Firestore [Medication] into what one card shows.
// ============================================================

class _MedicinePresentation {
  const _MedicinePresentation({
    required this.id,
    required this.name,
    required this.dose,
    required this.type,
    required this.frequency,
    required this.info,
    required this.asOf,
    required this.isArchived,
  });

  final String id;
  final String name;
  final String dose;
  final MedicineType type;
  final String frequency;

  /// Next dose, supply and course of this medicine (each may be unknown).
  final MedCardInfo info;

  /// The time [info] was worked out for.
  final DateTime asOf;
  final bool isArchived;

  IconData get typeIcon => medicineTypeIcon(type);

  String get typeImageAsset => type.imageAsset;

  bool get isLowStock => info.isLowStock;

  bool get isCourse => info.isCourse;

  /// The bar under the card: how far through a course, else how much of the
  /// package is left; null when neither is known.
  double? get barValue =>
      info.isCourse ? info.courseProgress : info.supplyProgress;

  bool get hasBar => info.isCourse || info.hasSupplyInfo;
}

// ============================================================
// HEADER AVATAR
// ============================================================

class AppAvatarPlaceholder extends StatelessWidget {
  const AppAvatarPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppAvatar(
      size: 35,
      ringColor: AppColors.surface,
      ringWidth: 2,
    );
  }
}

// ============================================================
// TAB BUTTON
// ============================================================

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // IntrinsicWidth keeps a tab as wide as its text inside a Wrap; the
    // minimum height is a comfortable 44 dp touch target.
    return IntrinsicWidth(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.formAccent : AppColors.surface,
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.surface : AppColors.formAccent,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MANAGE TILE
// ============================================================

class _ManageTile extends StatelessWidget {
  const _ManageTile({
    required this.imageAsset,
    required this.fallbackIcon,
    required this.label,
    required this.onTap,
    this.badge,
    this.pictureSize = _basePicture,
  });

  /// How big the picture is drawn (some pictures have more empty margin and
  /// need to be bigger to look the same size as the others).
  final double pictureSize;

  /// The picture of the tool (Inventory, Allergies, Side Effects, Pharmacy).
  final String imageAsset;

  /// Shown if the picture cannot be loaded.
  final IconData fallbackIcon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  static const double _basePicture = 44;

  /// Every picture sits in a slot this high, so the labels line up.
  static const double _slot = 54;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.035),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: _slot,
                    height: _slot,
                    child: Center(
                      child: SizedBox(
                        width: pictureSize,
                        height: pictureSize,
                        child: Image.asset(
                          imageAsset,
                          fit: BoxFit.contain,
                          // Decode small: it is shown at about 50 dp.
                          cacheWidth: (pictureSize * 3).round(),
                          errorBuilder: (context, error, stackTrace) => Icon(
                            fallbackIcon,
                            size: 26,
                            color: AppColors.formAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: AppColors.formAccent,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -6,
              right: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.lowBadgeBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.lowBadgeBorder,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: AppColors.lowBadgeText,
                    fontSize: 7,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// SWIPE MEDICINE CARD
// ============================================================

class _SwipeMedicineCard extends StatefulWidget {
  const _SwipeMedicineCard({
    required this.medicine,
    required this.onTap,
    required this.onDiscontinue,
  });

  final _MedicinePresentation medicine;
  final VoidCallback onTap;
  final VoidCallback onDiscontinue;

  @override
  State<_SwipeMedicineCard> createState() => _SwipeMedicineCardState();
}

class _SwipeMedicineCardState extends State<_SwipeMedicineCard> {
  static const double _actionWidth = 100;

  /// How far the card is slid open, 0..[_actionWidth], whatever the reading
  /// direction. Which way that is on screen depends on it: left in LTR, right
  /// in Arabic (the Discontinue action sits at the end of the card).
  double _open = 0;

  bool get _rtl => Directionality.of(context) == ui.TextDirection.rtl;

  /// The card's sideways shift on screen.
  double get _dragOffset => _rtl ? _open : -_open;

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      final opening = _rtl ? details.delta.dx : -details.delta.dx;
      _open = (_open + opening).clamp(0.0, _actionWidth);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    final opening = _rtl ? v : -v;
    setState(() {
      _open = (opening > 300 || _open > _actionWidth / 2) ? _actionWidth : 0;
    });
  }

  void _closeAction() {
    if (_open == 0) return;
    setState(() {
      _open = 0;
    });
  }

  void _handleDiscontinueTap() {
    _closeAction();
    widget.onDiscontinue();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: _actionWidth,
                child: Material(
                  color: AppColors.error,
                  child: InkWell(
                    onTap: _handleDiscontinueTap,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.archive_outlined,
                          color: AppColors.surface,
                          size: 23,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l10n.medsDiscontinue,
                          style: const TextStyle(
                            color: AppColors.surface,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(_dragOffset, 0, 0),
            child: Semantics(
              customSemanticsActions: {
                CustomSemanticsAction(label: l10n.medsDiscontinue):
                    _handleDiscontinueTap,
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: _handleDragUpdate,
                onHorizontalDragEnd: _handleDragEnd,
                onTap: () {
                  if (_open != 0) {
                    _closeAction();
                    return;
                  }
                  widget.onTap();
                },
                child: _MedicineCardContent(medicine: widget.medicine),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEDICINE CARD (archived — no swipe)
// ============================================================

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine, required this.onTap});

  final _MedicinePresentation medicine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _MedicineCardContent(medicine: medicine),
    );
  }
}

// ============================================================
// MEDICINE CARD CONTENT
// ============================================================

class _MedicineCardContent extends StatelessWidget {
  const _MedicineCardContent({required this.medicine});

  final _MedicinePresentation medicine;

  /// "Next: 8:30 AM", "Next: Tomorrow, 8:30 AM", "Next: Mon, 8:30 AM"; null
  /// when there is no next dose.
  static String? _nextDoseText(
    BuildContext context,
    MedCardInfo info,
    DateTime asOf,
  ) {
    final at = info.nextDoseAt;
    final offset = info.localDayOffset(asOf);
    if (at == null || offset == null) return null;

    final l10n = AppLocalizations.of(context);
    final time = formatDoseTime(context, at);

    if (offset <= 0) return l10n.medsNext(time);
    if (offset == 1) return l10n.medsNextTomorrow(time);

    final day = DateFormat.E(Localizations.localeOf(context).toString())
        .format(at.toLocal());
    return l10n.medsNextOn(day, time);
  }

  /// Under the bar: "Day 4 of 10" for a course, else the days of supply left
  /// (or the count when only the count is known).
  static String _barLabel(AppLocalizations l10n, MedCardInfo info) {
    if (info.isCourse) {
      return l10n.medsDayOf(info.courseDay!, info.courseTotalDays!);
    }
    final days = info.daysLeft;
    if (days != null) return l10n.medsDaysLeft(days);
    return info.stock!.supplyLabelFor(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final isLow = medicine.isLowStock;
    final isCourse = medicine.isCourse;
    final l10n = AppLocalizations.of(context);
    final info = medicine.info;
    final nextText = _nextDoseText(context, info, medicine.asOf);
    final endsText = isCourse && info.courseEndDate != null
        ? l10n.medsEnds(
            DateFormat.yMMMd(Localizations.localeOf(context).toString())
                .format(info.courseEndDate!),
          )
        : null;
    final line = isCourse ? endsText : nextText;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MedicinePhoto(
            assetPath: medicine.typeImageAsset,
            zoom: medicine.type.photoZoom,
            fallbackIcon: medicine.typeIcon,
            highlight: isLow,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        medicine.dose.isEmpty
                            ? medicine.name
                            : '${medicine.name} ${medicine.dose}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isLow)
                      _MedicineBadge(
                        text: l10n.medsLowStock,
                        background: AppColors.lowBadgeBackground,
                        foreground: AppColors.lowBadgeText,
                      )
                    else if (isCourse)
                      _MedicineBadge(
                        text: l10n.medsBadgeActive,
                        background: AppColors.successBackground,
                        foreground: AppColors.success,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${medicineTypeLabel(l10n, medicine.type)} · ${medicine.frequency}',
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 10,
                  ),
                ),
                // Only what is known: no "Next: —" for a medicine that has no
                // next dose (as-needed, finished, archived).
                if (line != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        isCourse
                            ? Icons.error_outline_rounded
                            : Icons.access_time_rounded,
                        size: 12,
                        color: isCourse
                            ? AppColors.lowBadgeText
                            : AppColors.formSubtitle,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isCourse
                                ? AppColors.lowBadgeText
                                : AppColors.formSubtitle,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (medicine.hasBar) ...[
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: medicine.barValue,
                                minHeight: 6,
                                backgroundColor: AppColors.progressTrackLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isLow
                                      ? AppColors.lowBadgeText
                                      : AppColors.formAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _barLabel(l10n, info),
                              style: TextStyle(
                                color: isLow
                                    ? AppColors.lowBadgeText
                                    : AppColors.formSubtitle,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Padding(
                        padding: EdgeInsets.only(top: 0),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.formSubtitle,
                          size: 19,
                        ),
                      ),
                    ],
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

// ============================================================
// MEDICINE PHOTO
//
// The round picture on a card: the photo of the medicine's kind (tablet,
// capsule, ...). If the photo cannot be loaded the kind's icon is shown.
// A low-stock medicine gets a thin warning ring.
// ============================================================

class _MedicinePhoto extends StatelessWidget {
  const _MedicinePhoto({
    required this.assetPath,
    required this.zoom,
    required this.fallbackIcon,
    required this.highlight,
  });

  final String assetPath;
  final double zoom;
  final IconData fallbackIcon;
  final bool highlight;

  static const double _size = 50;

  @override
  Widget build(BuildContext context) {
    final ringColor = highlight ? AppColors.lowBadgeText : Colors.transparent;

    return ExcludeSemantics(
      child: Container(
        key: const Key('medicine-photo'),
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardFill,
          border: Border.all(color: ringColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
              blurRadius: 5,
            ),
          ],
        ),
        child: ClipOval(
          child: Transform.scale(
            scale: zoom,
            child: Image.asset(
              assetPath,
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              // Decode small: the picture is shown at 50 dp.
              cacheWidth: (_size * 3).round(),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Icon(
                  fallbackIcon,
                  color: highlight
                      ? AppColors.lowBadgeText
                      : AppColors.formAccent,
                  size: 25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEDICINE BADGE
// ============================================================

class _MedicineBadge extends StatelessWidget {
  const _MedicineBadge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
