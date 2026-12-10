import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/pharmacy_repository.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'add_edit_pharmacy_data.dart';
import 'add_edit_pharmacy_screen.dart';
import 'inventory_data.dart';
import 'inventory_source.dart';
import 'pharmacy_info_data.dart';
import 'pharmacy_source.dart';
import '../../core/profile/profile_access.dart';

/// Pharmacy Details: the person's pharmacy, how to reach it, and which of
/// their medicines it supplies.
///
/// Shows the pharmacy asked for (else the primary one), its phone and address,
/// the linked medicines with their stock, and the opening hours when some were
/// saved. When there are several pharmacies a row of chips switches between
/// them. Call and Directions open the phone's dialer and maps; Edit and Add
/// open the form. Data is live, through a [PharmacySource] and an
/// [InventorySource].
class PharmacyInfoScreen extends StatefulWidget {
  const PharmacyInfoScreen({
    super.key,
    this.pharmacyId,
    this.pharmacySource,
    this.inventorySource,
    this.profileId,
    this.openUri,
    this.clock,
  });

  /// The pharmacy to show; the primary one when null.
  final String? pharmacyId;

  final PharmacySource? pharmacySource;
  final InventorySource? inventorySource;
  final String? profileId;

  /// Opens a link (phone dialer, maps). Real launcher unless a test gives one.
  final Future<bool> Function(Uri uri)? openUri;

  /// The time for open / closed (the real clock unless a test gives one).
  final DateTime Function()? clock;

  @override
  State<PharmacyInfoScreen> createState() => _PharmacyInfoScreenState();
}

class _PharmacyInfoScreenState extends State<PharmacyInfoScreen> {
  late final PharmacySource _pharmacySource =
      widget.pharmacySource ?? FirebasePharmacySource();
  late final InventorySource _inventorySource =
      widget.inventorySource ?? FirebaseInventorySource();

  StreamSubscription<List<Pharmacy>>? _pharmacySub;
  StreamSubscription<List<InventoryItem>>? _inventorySub;

  List<Pharmacy> _pharmacies = const [];
  List<InventoryItem> _inventory = const [];
  bool _loading = true;
  Object? _loadError;

  /// The pharmacy chosen with the chips (else the one asked for).
  String? _selectedId;

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  /// The pharmacy being shown; null when the person has none.
  PharmacyInfoData? get _current {
    final picked = pickPharmacy(
      _pharmacies,
      id: _selectedId ?? widget.pharmacyId,
    );
    return picked == null ? null : PharmacyInfoData.fromPharmacy(picked);
  }

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void dispose() {
    _pharmacySub?.cancel();
    _inventorySub?.cancel();
    super.dispose();
  }

  void _subscribe() {
    _pharmacySub?.cancel();
    _inventorySub?.cancel();
    final profileId = _profileId;

    if (profileId == null || profileId.isEmpty) {
      setState(() {
        _pharmacies = const [];
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _loadError = null;
    });

    _pharmacySub = _pharmacySource
        .watch(profileId)
        .listen(
          (list) {
            if (!mounted) return;
            setState(() {
              _pharmacies = list;
              _loading = false;
              _loadError = null;
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!mounted) return;
            setState(() {
              _loading = false;
              if (_pharmacies.isEmpty) _loadError = error;
            });
          },
        );

    // The linked medicines list is a bonus: if it fails the page still works.
    _inventorySub = _inventorySource.watch(profileId).listen((items) {
      if (!mounted) return;
      setState(() => _inventory = items);
    }, onError: (Object _, StackTrace _) {});
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  Future<bool> _open(Uri uri) {
    final opener = widget.openUri;
    if (opener != null) return opener(uri);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _tell(String message) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _callPharmacy(PharmacyInfoData pharmacy) async {
    final l10n = AppLocalizations.of(context);
    final phone = pharmacy.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) return _tell(l10n.pharmacyCannotOpenPhone);

    final ok = await _open(Uri(scheme: 'tel', path: phone));
    if (!ok) await _tell(l10n.pharmacyCannotOpenPhone);
  }

  Future<void> _openDirections(PharmacyInfoData pharmacy) async {
    final l10n = AppLocalizations.of(context);
    final address = pharmacy.address;
    if (address == null) return _tell(l10n.pharmacyNoAddress);

    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${pharmacy.name}, $address',
    });
    final ok = await _open(uri);
    if (!ok) await _tell(l10n.pharmacyCannotOpenMaps);
  }

  /// Adds a pharmacy (when [existing] is null) or changes the one shown.
  Future<void> _openForm({PharmacyInfoData? existing}) async {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    final profileId = _profileId;
    if (profileId == null) return;

    final l10n = AppLocalizations.of(context);
    // The form closes when the save is accepted; a slow or offline save is
    // kept on the phone and said so.
    SaveOutcome? outcome;
    final saved = await Navigator.of(context).push<AddEditPharmacyResult>(
      MaterialPageRoute(
        builder: (_) => AddEditPharmacyScreen(
          pharmacy: existing,
          medications: _inventory,
          pharmacyCount: _pharmacies.length,
          onSave: (result) async {
            outcome = await queuedWrite(
              () => _pharmacySource.save(profileId, result),
            );
          },
        ),
      ),
    );

    if (!mounted || saved == null) return;
    await _tell(
      outcome == SaveOutcome.queued
          ? l10n.savedQueuedNotice
          : l10n.pharmacySaved,
    );
  }

  void _onBottomNavigationTap(int index) {
    // A tap on the shared bottom bar opens that main tab directly (also the
    // Meds tab, which takes the person back to the main Meds screen).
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
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
                  child: _buildBody(),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const SkeletonList(count: 3);
    }

    if (_loadError != null) {
      return SizedBox(
        height: 260,
        child: ErrorRetryView(
          error: AppException.fromAny(_loadError!),
          retryKey: const Key('pharmacy-retry'),
          onRetry: _subscribe,
        ),
      );
    }

    final pharmacy = _current;
    if (pharmacy == null) {
      return Container(
        key: const Key('pharmacy-empty'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 8),
        child: Column(
          children: [
            const Icon(
              Icons.local_pharmacy_outlined,
              color: AppColors.inventoryOk,
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.pharmacyEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const Key('pharmacy-add'),
              onPressed: _openForm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.inventoryOk,
                foregroundColor: AppColors.surface,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.pharmacyAdd),
            ),
          ],
        ),
      );
    }

    final linked = pharmacy.linkedInventoryItems(_inventory);

    return Column(
      children: [
        if (_pharmacies.length > 1) ...[
          _buildSwitcher(pharmacy),
          const SizedBox(height: 14),
        ],
        _buildPharmacyHero(pharmacy),
        const SizedBox(height: 16),
        _buildContactCard(pharmacy),
        const SizedBox(height: 16),
        _buildLinkedMedications(linked),
        if (pharmacy.hasOpeningHours) ...[
          const SizedBox(height: 16),
          _buildOpeningHours(pharmacy),
        ],
        const SizedBox(height: 18),
        _buildEditButton(pharmacy),
        const SizedBox(height: 10),
        _buildAddAnotherButton(),
      ],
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
          padding: const EdgeInsets.fromLTRB(14, 8, 18, 12),
          child: Row(
            children: [
              IconButton(
                key: const Key('pharmacy-back'),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 25,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).pharmacyTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Shows the selected profile's picture.
              const AppAvatar(
                size: 34,
                ringColor: AppColors.surface,
                ringWidth: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SWITCHER (several pharmacies)
  // ============================================================

  Widget _buildSwitcher(PharmacyInfoData shown) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final p in _pharmacies)
            ChoiceChip(
              key: Key('pharmacy-chip-${p.id}'),
              label: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
              selected: p.id == shown.id,
              onSelected: (_) => setState(() => _selectedId = p.id),
              selectedColor: AppColors.inventoryOkBackground,
              backgroundColor: AppColors.inventoryFilterBackground,
              checkmarkColor: AppColors.inventoryOk,
            ),
        ],
      ),
    );
  }

  // ============================================================
  // CARD SHELL
  // ============================================================

  Widget _card({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.fromLTRB(15, 15, 15, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.inventoryCardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildPharmacyHero(PharmacyInfoData pharmacy) {
    final l10n = AppLocalizations.of(context);
    final now = _now;
    final isOpen = pharmacy.isOpenAt(now);
    final closes = pharmacy.closesAt(now);
    final color = isOpen ? AppColors.inventoryOk : AppColors.inventoryLow;

    return _card(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.inventoryOkBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_pharmacy_outlined,
              color: AppColors.inventoryOk,
              size: 27,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            pharmacy.name,
            key: const Key('pharmacy-name'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          if (pharmacy.hasOpeningHours) ...[
            const SizedBox(height: 6),
            Text(
              closes != null
                  ? l10n.pharmacyOpenUntil(closes)
                  : (isOpen
                        ? l10n.pharmacyOpenNowText
                        : l10n.pharmacyClosedText),
              key: const Key('pharmacy-open-status'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isOpen
                    ? AppColors.inventoryOkBackground
                    : AppColors.inventoryLowBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      isOpen
                          ? l10n.pharmacyOpenNowBadge
                          : l10n.pharmacyClosedBadge,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // CONTACT
  // ============================================================

  Widget _buildContactCard(PharmacyInfoData pharmacy) {
    final l10n = AppLocalizations.of(context);
    final hasPhone = pharmacy.hasPhone;
    final address = pharmacy.address;

    return _card(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.pharmacyContact.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (pharmacy.isPrimary)
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        color: AppColors.inventoryOk,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          l10n.pharmacyPrimary,
                          key: const Key('pharmacy-primary'),
                          style: const TextStyle(
                            color: AppColors.inventoryOk,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (hasPhone || address != null) const SizedBox(height: 16),
          if (hasPhone)
            _contactRow(
              icon: Icons.phone_outlined,
              title: pharmacy.phone,
              onTap: () => _callPharmacy(pharmacy),
            ),
          if (hasPhone && address != null) const SizedBox(height: 14),
          if (address != null)
            _contactRow(
              icon: Icons.location_on_outlined,
              title: address,
              onTap: () => _openDirections(pharmacy),
            ),
          if (hasPhone || address != null) ...[
            const SizedBox(height: 17),
            Row(
              children: [
                if (hasPhone)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        key: const Key('pharmacy-call'),
                        onPressed: () => _callPharmacy(pharmacy),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.inventoryOk,
                          foregroundColor: AppColors.surface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.phone_outlined, size: 19),
                        label: Text(
                          l10n.pharmacyCall,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (hasPhone && address != null) const SizedBox(width: 10),
                if (address != null)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        key: const Key('pharmacy-directions'),
                        onPressed: () => _openDirections(pharmacy),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.inventoryAdjustBackground,
                          foregroundColor: AppColors.inventoryOk,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.near_me_outlined, size: 19),
                        label: Text(
                          l10n.pharmacyDirections,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _contactRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.inventoryOkBackground,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: AppColors.inventoryOk, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.fieldHint,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LINKED MEDICINES
  // ============================================================

  Widget _buildLinkedMedications(List<InventoryItem> linked) {
    final l10n = AppLocalizations.of(context);
    final low = linked.where((item) => item.isLowStock).toList();

    return _card(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.pharmacyLinkedTitle.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.inventoryFilterBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    l10n.pharmacyLinkedCount(linked.length),
                    key: const Key('pharmacy-linked-count'),
                    style: const TextStyle(
                      color: AppColors.formSubtitle,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (linked.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                l10n.pharmacyNoneLinked,
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 13,
                ),
              ),
            )
          else
            for (var i = 0; i < linked.length; i++) ...[
              _linkedMedicationRow(linked[i]),
              if (i != linked.length - 1) const SizedBox(height: 12),
            ],
          if (low.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.inventoryLow,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _lowStockMessage(l10n, low.first),
                    key: const Key('pharmacy-low-message'),
                    style: const TextStyle(
                      color: AppColors.formSubtitle,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Days are only quoted when they can be worked out.
  static String _lowStockMessage(AppLocalizations l10n, InventoryItem item) {
    if (item.hasSupplyEstimate) {
      return l10n.pharmacyLowIn(item.medicineName, item.estimatedDaysRemaining);
    }
    return l10n.pharmacyLowNow(item.medicineName);
  }

  Widget _linkedMedicationRow(InventoryItem item) {
    final l10n = AppLocalizations.of(context);
    final statusColor = item.isLowStock
        ? AppColors.inventoryLow
        : AppColors.inventoryOk;

    return Row(
      children: [
        _medicineImage(item, statusColor),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.supplyLabelFor(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 12,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
        // A count that was never set is neither LOW nor OK.
        if (item.countKnown) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: item.isLowStock
                  ? AppColors.inventoryLowBackground
                  : AppColors.inventoryOkBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              item.isLowStock
                  ? l10n.inventoryStatusLow
                  : l10n.inventoryStatusOk,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _medicineImage(InventoryItem item, Color fallbackColor) {
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.cardFill,
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        item.medicineImageAsset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            _medicineTypeIcon(item.medicineType),
            color: fallbackColor,
            size: 21,
          );
        },
      ),
    );
  }

  IconData _medicineTypeIcon(MedicineType type) {
    switch (type) {
      case MedicineType.tablet:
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

  // ============================================================
  // OPENING HOURS
  // ============================================================

  Widget _buildOpeningHours(PharmacyInfoData pharmacy) {
    final l10n = AppLocalizations.of(context);

    return _card(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.pharmacyHoursTitle.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.inventoryOk,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 15),
          for (var i = 0; i < pharmacy.openingHours.length; i++) ...[
            _openingHourRow(pharmacy.openingHours[i], l10n),
            if (i != pharmacy.openingHours.length - 1)
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _openingHourRow(PharmacyOpeningHours hours, AppLocalizations l10n) {
    final closed = hours.isClosed;
    final color = closed ? AppColors.inventoryLow : AppColors.inventoryOk;

    return Row(
      children: [
        Expanded(
          child: Text(
            hours.label,
            style: const TextStyle(
              color: AppColors.formAccent,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (closed)
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsetsDirectional.only(end: 6),
            decoration: const BoxDecoration(
              color: AppColors.inventoryLow,
              shape: BoxShape.circle,
            ),
          ),
        Flexible(
          child: Text(
            closed
                ? l10n.pharmacyClosedText
                : '${hours.openTime} – ${hours.closeTime}',
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: closed ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EDIT / ADD
  // ============================================================

  Widget _buildEditButton(PharmacyInfoData pharmacy) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        key: const Key('pharmacy-edit'),
        onPressed: () => _openForm(existing: pharmacy),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.inventoryAdjustBackground,
          foregroundColor: AppColors.inventoryOk,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.edit_outlined, size: 19),
        label: Text(
          l10n.pharmacyEditDetails,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildAddAnotherButton() {
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      key: const Key('pharmacy-add-another'),
      onPressed: _openForm,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.inventoryOk,
        minimumSize: const Size(48, 44),
      ),
      icon: const Icon(Icons.add_rounded, size: 19),
      label: Text(
        l10n.pharmacyAddAnother,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}
