import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'adjust_inventory_count_sheet.dart';
import 'inventory_data.dart';
import 'inventory_source.dart';
import 'refill_alert_detail_screen.dart';
import '../../core/profile/profile_access.dart';

/// ============================================================
/// INVENTORY
///
/// PURPOSE:
/// Real-time remaining medication supply.
///
/// Features:
/// • Remaining quantity
/// • Estimated days-of-supply
/// • LOW / OK calculated status
/// • All / Low Stock / OK filters
/// • Manual count adjustment
/// • Refill Detail navigation
///
/// Data: the real stock of the selected profile, live, through an
/// [InventorySource]. A corrected count is saved with a record of the change.
/// ============================================================
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, this.source, this.profileId});

  /// Where the stock comes from (Firestore unless a test gives another).
  final InventorySource? source;

  /// The profile whose stock is shown (the selected profile unless given).
  final String? profileId;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

enum _InventoryFilter { all, lowStock, ok }

class _InventoryScreenState extends State<InventoryScreen> {
  _InventoryFilter _selectedFilter = _InventoryFilter.all;

  late final InventorySource _source =
      widget.source ?? FirebaseInventorySource();

  StreamSubscription<List<InventoryItem>>? _subscription;
  List<InventoryItem> _items = const [];
  bool _loading = true;
  Object? _loadError;

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _subscribe() {
    _subscription?.cancel();
    final profileId = _profileId;

    if (profileId == null || profileId.isEmpty) {
      setState(() {
        _items = const [];
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _loadError = null;
    });

    _subscription = _source
        .watch(profileId)
        .listen(
          (items) {
            if (!mounted) return;
            setState(() {
              _items = items;
              _loading = false;
              _loadError = null;
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!mounted) return;
            setState(() {
              _loading = false;
              // Keep the last list when there is one.
              if (_items.isEmpty) _loadError = error;
            });
          },
        );
  }

  // ============================================================
  // COMPUTED DATA
  // ============================================================

  int get _lowStockCount => InventoryData.lowStockCount(_items);

  List<InventoryItem> get _visibleItems {
    switch (_selectedFilter) {
      case _InventoryFilter.all:
        return _items;

      case _InventoryFilter.lowStock:
        return _items.where((item) => item.isLowStock).toList();

      case _InventoryFilter.ok:
        return _items
            .where((item) => item.countKnown && !item.isLowStock)
            .toList();
    }
  }

  // ============================================================
  // ADJUST COUNT
  // ============================================================

  Future<void> _adjustCount(InventoryItem item) async {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    final profileId = _profileId;
    final result = await showAdjustInventoryCountSheet(context, item: item);

    // Cancel / outside tap / back: nothing is saved.
    if (!mounted || result == null || profileId == null) {
      return;
    }

    // Safety: the result must be for this medication.
    if (result.medicationId != item.medicationId) {
      return;
    }

    // The count may have changed (a dose was taken) while the sheet was open:
    // the person said what the count IS now, so work from the latest stock.
    final latest = _items.firstWhere(
      (i) => i.medicationId == item.medicationId,
      orElse: () => item,
    );

    // Same count as before: nothing to save (and no empty entry in the log).
    if (latest.countKnown &&
        latest.remainingQuantity == result.remainingQuantity) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final outcome = await queuedWrite(
        () => _source.setCount(
          profileId: profileId,
          item: latest,
          newQuantity: result.remainingQuantity,
          reason: result.reason,
        ),
      );
      // The live list shows the new count by itself.
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              outcome == SaveOutcome.queued
                  ? l10n.savedQueuedNotice
                  : l10n.inventoryCountUpdated(
                      item.medicineName,
                      result.remainingQuantity,
                    ),
            ),
          ),
        );
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.inventoryCountSaveFailed} '
              '${AppErrorText.of(l10n, e)}',
            ),
          ),
        );
    }
  }

  // ============================================================
  // REFILL DETAIL
  // ============================================================

  Future<void> _openRefillDetail(InventoryItem item) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RefillAlertDetailScreen(inventoryItem: item, profileId: _profileId),
      ),
    );
    // The live list shows any change by itself.
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void _onBottomNavigationTap(int index) {
    // Inventory is a child of the Meds tab: a tap on the shared bottom bar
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
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                  child: Column(
                    children: [
                      _buildSummary(),

                      const SizedBox(height: 14),

                      _buildFilters(),

                      const SizedBox(height: 12),

                      _buildInventoryList(),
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
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 13),
          child: Row(
            children: [
              IconButton(
                key: const Key('inventory-back'),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),

              const SizedBox(width: 3),

              Expanded(
                child: Text(
                  AppLocalizations.of(context).inventoryTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Shows the selected profile's picture.
              const AppAvatar(
                size: 32,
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
  // SUMMARY
  // ============================================================

  Widget _buildSummary() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.inventoryCardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.inventoryMedicationsCount(_items.length),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  l10n.inventoryTrackedSupply,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          if (_lowStockCount > 0)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.inventoryLowBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.inventoryLow,
                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: 5),

                    Flexible(
                      child: Text(
                        l10n.inventoryLowStockCount(_lowStockCount),
                        style: const TextStyle(
                          color: AppColors.inventoryLow,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTERS
  // ============================================================

  Widget _buildFilters() {
    final l10n = AppLocalizations.of(context);
    // Wrap, not Row: on a small phone or with long translations the chips go
    // on to a second line instead of overflowing.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _filterButton(
            title: l10n.inventoryFilterAll,
            filter: _InventoryFilter.all,
          ),

          _filterButton(
            title: l10n.inventoryFilterLow,
            filter: _InventoryFilter.lowStock,
          ),

          _filterButton(
            title: l10n.inventoryFilterOk,
            filter: _InventoryFilter.ok,
          ),
        ],
      ),
    );
  }

  Widget _filterButton({
    required String title,
    required _InventoryFilter filter,
  }) {
    final selected = _selectedFilter == filter;

    // IntrinsicWidth: inside a Wrap the chip would otherwise stretch to the
    // full width (its Container centres its text).
    return IntrinsicWidth(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.formAccent
                : AppColors.inventoryFilterBackground,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected
                  ? AppColors.surface
                  : filter == _InventoryFilter.lowStock
                  ? AppColors.inventoryLow
                  : AppColors.formAccent,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INVENTORY LIST
  // ============================================================

  Widget _buildInventoryList() {
    final l10n = AppLocalizations.of(context);
    final items = _visibleItems;

    if (_loading) {
      return const SkeletonList(count: 3);
    }

    if (_loadError != null) {
      return SizedBox(
        height: 260,
        child: ErrorRetryView(
          error: AppException.fromAny(_loadError!),
          retryKey: const Key('inventory-retry'),
          onRetry: _subscribe,
        ),
      );
    }

    if (_items.isEmpty) {
      return Container(
        key: const Key('inventory-empty'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 12),
        alignment: Alignment.center,
        child: Text(
          l10n.inventoryEmpty,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
        ),
      );
    }

    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30),
        alignment: Alignment.center,
        child: Text(
          l10n.inventoryEmptyFilter,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
        ),
      );
    }

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: _inventoryCard(item),
        );
      }).toList(),
    );
  }

  Widget _inventoryCard(InventoryItem item) {
    final low = item.isLowStock;

    final statusColor = low ? AppColors.inventoryLow : AppColors.inventoryOk;

    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: () {
        _adjustCount(item);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _medicineImage(item, statusColor),

                const SizedBox(width: 10),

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
                          fontSize: 15,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        item.supplyLabelFor(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.formAccent,
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                if (item.countKnown)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: low
                          ? AppColors.inventoryLowBackground
                          : AppColors.inventoryOkBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      low ? l10n.inventoryStatusLow : l10n.inventoryStatusOk,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 11),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: item.supplyProgress,
                minHeight: 6,
                backgroundColor: AppColors.inventoryProgressTrack,
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),

            const SizedBox(height: 10),

            if (!item.countKnown)
              _countNotSetActions(item)
            else if (low)
              _lowStockActions(item)
            else
              _okStockActions(item),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // COUNT NOT SET
  // ============================================================

  Widget _countNotSetActions(InventoryItem item) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          const Icon(
            Icons.edit_note_rounded,
            color: AppColors.formAccent,
            size: 18,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.inventoryCountNotSetHelp,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontSize: 12,
                height: 1.2,
              ),
            ),
          ),
          TextButton(
            key: const Key('inventory-set-count'),
            onPressed: () => _adjustCount(item),
            style: TextButton.styleFrom(minimumSize: const Size(48, 40)),
            child: Text(
              l10n.inventorySetCount,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOW STOCK ACTIONS
  // ============================================================

  Widget _lowStockActions(InventoryItem item) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.inventoryLow,
              size: 17,
            ),

            const SizedBox(width: 6),

            Expanded(
              child: Text(
                l10n.inventoryRunningLow,
                style: const TextStyle(
                  color: AppColors.inventoryLow,
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 42,
                child: FilledButton(
                  onPressed: () {
                    _openRefillDetail(item);
                  },
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.inventoryLow,
                    foregroundColor: AppColors.surface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    l10n.inventoryRefill,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 9),

            Expanded(
              child: SizedBox(
                height: 42,
                child: FilledButton(
                  onPressed: () {
                    _adjustCount(item);
                  },
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.inventoryAdjustBackground,
                    foregroundColor: AppColors.formAccent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    l10n.inventoryAdjustCount,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // OK STOCK ACTIONS
  // ============================================================

  /// What can be said for stock that is not low: only what the count and the
  /// daily use support.
  static String _okLine(AppLocalizations l10n, InventoryItem item) {
    if (!item.hasSupplyEstimate) return l10n.inventoryNoEstimate;
    final days = item.estimatedDaysRemaining;
    if (days >= 25) return l10n.inventorySufficient;
    return l10n.inventoryEnoughFor(l10n.inventorySupplyDays(days));
  }

  Widget _okStockActions(InventoryItem item) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.inventoryOk,
            size: 16,
          ),

          const SizedBox(width: 6),

          Expanded(
            child: Text(
              _okLine(l10n, item),
              key: const Key('inventory-ok-line'),
              style: const TextStyle(
                color: AppColors.inventoryOk,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          TextButton(
            onPressed: () {
              _adjustCount(item);
            },
            style: TextButton.styleFrom(
              minimumSize: const Size(40, 30),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.inventoryEdit,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MEDICINE IMAGE
  // ============================================================

  Widget _medicineImage(InventoryItem item, Color fallbackColor) {
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.cardFill,
        shape: BoxShape.circle,
      ),
      child: Transform.scale(
        scale: item.medicineType.photoZoom,
        child: Image.asset(
          item.medicineImageAsset,
          fit: BoxFit.cover,
          cacheWidth: 132,
          errorBuilder: (context, error, stackTrace) {
            return Icon(item.medicineType.icon, color: fallbackColor, size: 22);
          },
        ),
      ),
    );
  }
}
