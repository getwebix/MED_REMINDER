import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/pharmacy_repository.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'adjust_inventory_count_data.dart';
import 'adjust_inventory_count_sheet.dart';
import 'inventory_data.dart';
import 'inventory_source.dart';
import 'pharmacy_info_screen.dart';
import 'pharmacy_source.dart';
import 'refill_alert_detail_data.dart';
import '../../core/profile/profile_access.dart';

/// Refill Alert Detail: what is known about a medicine whose supply is running
/// low, and what can be done about it.
///
/// Shows the medicine, the count left, the estimated run-out day (only when it
/// can be worked out), and the pharmacy that supplies it (else the primary
/// one). Actions: Mark as Refilled (a full package is back; saved with the
/// reason "refill") and Call Pharmacy. The stock is live.
class RefillAlertDetailScreen extends StatefulWidget {
  const RefillAlertDetailScreen({
    super.key,
    required this.inventoryItem,
    this.profileId,
    this.inventorySource,
    this.pharmacySource,
    this.openUri,
    this.clock,
  });

  final InventoryItem inventoryItem;

  /// The profile of the medicine (the selected profile unless given).
  final String? profileId;

  final InventorySource? inventorySource;
  final PharmacySource? pharmacySource;

  /// Opens a link (phone dialer). Real launcher unless a test gives one.
  final Future<bool> Function(Uri uri)? openUri;

  /// Today, for the run-out day (the real clock unless a test gives one).
  final DateTime Function()? clock;

  @override
  State<RefillAlertDetailScreen> createState() =>
      _RefillAlertDetailScreenState();
}

class _RefillAlertDetailScreenState extends State<RefillAlertDetailScreen> {
  /// The latest stock of this medicine (the one the screen was opened with
  /// until the live stock arrives).
  late InventoryItem _item = widget.inventoryItem;
  StreamSubscription<List<InventoryItem>>? _stockSub;

  late final InventorySource _inventorySource =
      widget.inventorySource ?? FirebaseInventorySource();
  late final PharmacySource _pharmacySource =
      widget.pharmacySource ?? FirebasePharmacySource();

  StreamSubscription<List<Pharmacy>>? _pharmacySub;

  /// The pharmacy that supplies this medicine; null when there is none.
  RefillPharmacyInfo? _pharmacy;

  bool _saving = false;

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  @override
  void initState() {
    super.initState();

    final profileId = _profileId;
    if (profileId != null && profileId.isNotEmpty) {
      // The stock is live: a count changed elsewhere shows here at once.
      _stockSub = _inventorySource.watch(profileId).listen(
        (items) {
          if (!mounted) return;
          for (final i in items) {
            if (i.medicationId == widget.inventoryItem.medicationId) {
              setState(() => _item = i);
              return;
            }
          }
        },
        // Without it the screen shows the stock it was opened with.
        onError: (Object _, StackTrace _) {},
      );
      _pharmacySub = _pharmacySource.watch(profileId).listen(
        (list) {
          if (!mounted) return;
          final picked = pharmacyForMedication(
            list,
            widget.inventoryItem.medicationId,
          );
          setState(() {
            _pharmacy = picked == null
                ? null
                : RefillPharmacyInfo(
                    id: picked.id,
                    name: picked.name,
                    phoneNumber: picked.phone.trim().isEmpty
                        ? null
                        : picked.phone.trim(),
                  );
          });
        },
        // Without the pharmacy the screen still works.
        onError: (Object _, StackTrace _) {},
      );
    }
  }

  @override
  void dispose() {
    _pharmacySub?.cancel();
    _stockSub?.cancel();
    super.dispose();
  }

  // ============================================================
  // MARK AS REFILLED
  // ============================================================

  Future<void> _markAsRefilled() async {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    final profileId = _profileId;
    if (profileId == null || _saving) return;

    final item = _item;
    var newQuantity = item.packageQuantity;
    var reason = InventoryReason.refill;

    // A full package is only a refill when it is more than what is left. When
    // the package size is not known (or the count is already above it), ask
    // for the new count instead of "saving" the same number.
    final packageKnownAndHigher =
        item.packageQuantity > 0 &&
        (!item.countKnown || item.packageQuantity > item.remainingQuantity);
    if (!packageKnownAndHigher) {
      final result = await showAdjustInventoryCountSheet(
        context,
        item: item,
        initialReason: InventoryReason.refill,
      );
      if (!mounted || result == null) return;
      if (result.medicationId != item.medicationId) return;
      newQuantity = result.remainingQuantity;
      reason = result.reason;
      if (item.countKnown && newQuantity == item.remainingQuantity) return;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      final outcome = await queuedWrite(
        () => _inventorySource.setCount(
          profileId: profileId,
          item: item,
          newQuantity: newQuantity,
          reason: reason,
        ),
      );
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              outcome == SaveOutcome.queued
                  ? l10n.savedQueuedNotice
                  : l10n.refillMarked(item.medicineName),
            ),
          ),
        );
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.refillSaveFailed} ${AppErrorText.of(l10n, e)}',
            ),
          ),
        );
    }
  }

  // ============================================================
  // CALL PHARMACY
  // ============================================================

  Future<void> _callPharmacy() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final phone = (_pharmacy?.phoneNumber ?? '').replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    var ok = false;
    if (phone.isNotEmpty) {
      final uri = Uri(scheme: 'tel', path: phone);
      final opener = widget.openUri;
      ok = opener != null
          ? await opener(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
    }

    if (!ok && mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.pharmacyCannotOpenPhone)));
    }
  }

  // ============================================================
  // PHARMACY INFO
  // ============================================================

  void _openPharmacyInfo() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PharmacyInfoScreen(pharmacyId: _pharmacy?.id),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void _onBottomNavigationTap(int index) {
    // This screen is a child of the Meds tab: a tap on the shared bottom bar
    // opens that main tab directly.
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
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                  child: Column(
                    children: [
                      _buildMedicationCard(),

                      const SizedBox(height: 14),

                      _buildRunOutCard(),

                      const SizedBox(height: 14),

                      _buildPharmacyCard(),

                      const SizedBox(height: 16),

                      _buildMarkRefilledButton(),

                      if (_pharmacy?.phoneNumber != null) ...[
                        const SizedBox(height: 10),

                        _buildCallPharmacyButton(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // The shared bottom navigation of the app.
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: _onBottomNavigationTap,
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
          padding: const EdgeInsets.fromLTRB(18, 11, 18, 14),
          child: Row(
            children: [
              IconButton(
                key: const Key('refill-back'),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),

              const SizedBox(width: 4),

              Expanded(
                child: Text(
                  AppLocalizations.of(context).refillTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Shows the selected profile's picture.
              const AppAvatar(
                size: 34,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MEDICATION SUMMARY
  // ============================================================

  Widget _buildMedicationCard() {
    final item = _item;
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 17, 15, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: AppColors.inventoryCardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _medicineImage(item),

              const SizedBox(width: 12),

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
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      !item.countKnown
                          ? l10n.inventoryCountNotSet
                          : item.isLowStock
                          ? l10n.refillStatusLow
                          : l10n.refillStatusOk,
                      key: const Key('refill-status'),
                      style: const TextStyle(
                        color: AppColors.formAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            // A count that was never set is not "0".
            item.countKnown ? '${item.remainingQuantity}' : '—',
            key: const Key('refill-count'),
            style: const TextStyle(
              color: AppColors.formAccent,
              fontSize: 29,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            l10n.refillUnitsRemaining(
              inventoryUnitLabel(l10n, item.remainingQuantity, item.unitLabel),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formAccent,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 16),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: item.supplyProgress,
              minHeight: 6,
              backgroundColor: AppColors.inventoryProgressTrack,
              valueColor: AlwaysStoppedAnimation<Color>(
                item.isLowStock
                    ? AppColors.inventoryLow
                    : AppColors.inventoryOk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RUN OUT DATE
  // ============================================================

  Widget _buildRunOutCard() {
    final l10n = AppLocalizations.of(context);
    final data = RefillAlertDetailData.fromInventoryItem(
      _item,
      now: (widget.clock ?? DateTime.now)(),
    );
    final runOut = data.estimatedRunOutDate;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.inventoryCardShadow,
            blurRadius: 7,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.formAccent,
            size: 21,
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Text(
              l10n.refillRunsOut,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Text(
              // Only a day that can really be worked out is shown.
              runOut == null
                  ? l10n.refillRunOutUnknown
                  : DateFormat.yMMMEd(
                      Localizations.localeOf(context).toString(),
                    ).format(runOut),
              key: const Key('refill-run-out'),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PHARMACY
  // ============================================================

  Widget _buildPharmacyCard() {
    final pharmacy = _pharmacy;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: _openPharmacyInfo,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 17),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(13),
            boxShadow: const [
              BoxShadow(
                color: AppColors.inventoryCardShadow,
                blurRadius: 7,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.refillYourPharmacy.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.formSubtitle,
                  fontSize: 12,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.inventoryOkBackground,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.local_pharmacy_outlined,
                      color: AppColors.inventoryOk,
                      size: 22,
                    ),
                  ),

                  const SizedBox(width: 11),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pharmacy?.name ?? l10n.refillNoPharmacy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        if (pharmacy?.openStatus != null) ...[
                          const SizedBox(height: 5),

                          Text(
                            pharmacy!.openStatus!,
                            style: const TextStyle(
                              color: AppColors.inventoryOk,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 6),

                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.formSubtitle,
                    size: 20,
                  ),

                  const SizedBox(width: 6),

                  if (pharmacy?.phoneNumber != null)
                    Tooltip(
                      message: l10n.refillCallPharmacy,
                      child: InkWell(
                        key: const Key('refill-call-icon'),
                        onTap: _callPharmacy,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.inventoryOkBackground,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.phone_outlined,
                            color: AppColors.inventoryOk,
                            size: 20,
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

  // ============================================================
  // BUTTONS
  // ============================================================

  Widget _buildMarkRefilledButton() {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        key: const Key('refill-mark'),
        onPressed: _saving ? null : _markAsRefilled,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.inventoryOk,
          foregroundColor: AppColors.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
        label: Text(
          l10n.refillMarkRefilled,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildCallPharmacyButton() {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        key: const Key('refill-call'),
        onPressed: _callPharmacy,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.inventoryAdjustBackground,
          foregroundColor: AppColors.inventoryOk,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.phone_in_talk_outlined, size: 19),
        label: Text(
          l10n.refillCallPharmacy,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ============================================================
  // MEDICINE IMAGE
  // ============================================================

  Widget _medicineImage(InventoryItem item) {
    return Container(
      width: 48,
      height: 48,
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
            color: AppColors.formAccent,
            size: 24,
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
}
