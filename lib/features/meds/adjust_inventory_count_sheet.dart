import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';
import 'adjust_inventory_count_data.dart';
import 'inventory_data.dart';

/// Bottom sheet to correct the count of one medicine.
///
/// The person types the number (or uses − / +, or a quick option), says why the
/// count changes (refilled, corrected, lost or damaged) and saves. The sheet
/// only returns the choice; the caller saves it.
///
/// Returns an [AdjustInventoryCountResult] on Save, or null on Cancel, a tap
/// outside or Back.
Future<AdjustInventoryCountResult?> showAdjustInventoryCountSheet(
  BuildContext context, {
  required InventoryItem item,
  String initialReason = InventoryReason.correction,
}) {
  return showModalBottomSheet<AdjustInventoryCountResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.headerDark.withValues(alpha: 0.38),
    builder: (_) {
      return _AdjustInventoryCountSheet(
        item: item,
        initialReason: initialReason,
      );
    },
  );
}

class _AdjustInventoryCountSheet extends StatefulWidget {
  const _AdjustInventoryCountSheet({
    required this.item,
    required this.initialReason,
  });

  final InventoryItem item;
  final String initialReason;

  @override
  State<_AdjustInventoryCountSheet> createState() =>
      _AdjustInventoryCountSheetState();
}

class _AdjustInventoryCountSheetState
    extends State<_AdjustInventoryCountSheet> {
  /// The most the stock rules accept.
  static const int _maxCount = 100000;

  late final TextEditingController _countController;

  /// Null while the field is empty (nothing to save yet).
  int? _count;

  late String _reason = widget.initialReason;

  @override
  void initState() {
    super.initState();
    // A count that was never set starts empty: it is not "0".
    _count = widget.item.countKnown ? widget.item.remainingQuantity : null;
    _countController = TextEditingController(text: _count?.toString() ?? '');
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  void _setCount(int? value, {String? reason}) {
    setState(() {
      _count = value;
      _countController.text = value?.toString() ?? '';
      _countController.selection = TextSelection.collapsed(
        offset: _countController.text.length,
      );
      if (reason != null) _reason = reason;
    });
  }

  void _decrease() {
    final now = _count ?? 0;
    if (now <= 0) return;
    _setCount(now - 1);
  }

  void _increase() {
    final now = _count ?? 0;
    if (now >= _maxCount) return;
    _setCount(now + 1);
  }

  void _onTyped(String text) {
    setState(() {
      _count = text.isEmpty ? null : int.tryParse(text);
    });
  }

  void _selectQuickOption(InventoryCountQuickOption option) {
    // "After refill" says the reason by itself.
    _setCount(
      option.quantity.clamp(0, _maxCount),
      reason: option.isRefill ? InventoryReason.refill : null,
    );
  }

  void _save() {
    final count = _count;
    if (count == null) return;
    Navigator.of(context).pop(
      AdjustInventoryCountResult(
        medicationId: widget.item.medicationId,
        remainingQuantity: count,
        reason: _reason,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    final refillOption = AdjustInventoryCountData.refillOption(
      l10n,
      widget.item,
    );
    final secondaryOption = AdjustInventoryCountData.secondaryOption(
      l10n,
      widget.item,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.inventoryProgressTrack,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 13),
              Text(
                l10n.inventoryAdjustCount,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _MedicineSummary(item: widget.item),
              const SizedBox(height: 17),
              _buildCounter(l10n),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickOptionChip(
                    key: const Key('adjust-quick-refill'),
                    option: refillOption,
                    onTap: () => _selectQuickOption(refillOption),
                  ),
                  _QuickOptionChip(
                    key: const Key('adjust-quick-second'),
                    option: secondaryOption,
                    onTap: () => _selectQuickOption(secondaryOption),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.inventoryReasonLabel,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _reasonChip(
                      const Key('adjust-reason-refill'),
                      l10n.inventoryReasonRefill,
                      InventoryReason.refill,
                    ),
                    _reasonChip(
                      const Key('adjust-reason-correction'),
                      l10n.inventoryReasonCorrection,
                      InventoryReason.correction,
                    ),
                    _reasonChip(
                      const Key('adjust-reason-lost'),
                      l10n.inventoryReasonLost,
                      InventoryReason.lostOrDamaged,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  key: const Key('adjust-save'),
                  onPressed: _count == null ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.inventoryOk,
                    foregroundColor: AppColors.surface,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.inventoryAdjustSave,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Icon(Icons.check_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                key: const Key('adjust-cancel'),
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.formAccent,
                  minimumSize: const Size(80, 40),
                ),
                child: Text(
                  l10n.cancel,
                  style: const TextStyle(
                    fontSize: 13,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounter(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CounterButton(
          key: const Key('adjust-minus'),
          icon: Icons.remove_rounded,
          filled: false,
          tooltip: l10n.inventoryDecrease,
          onTap: _decrease,
        ),
        const SizedBox(width: 18),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('adjust-count-field'),
                  controller: _countController,
                  onChanged: _onTyped,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                    _MaxCountFormatter(_maxCount),
                  ],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: l10n.inventoryCountField,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelStyle: const TextStyle(
                      color: AppColors.formAccent,
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.inventoryBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.formAccent),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  inventoryUnitLabel(
                    l10n,
                    _count ?? 0,
                    widget.item.unitLabel,
                  ).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 18),
        _CounterButton(
          key: const Key('adjust-plus'),
          icon: Icons.add_rounded,
          filled: true,
          tooltip: l10n.inventoryIncrease,
          onTap: _increase,
        ),
      ],
    );
  }

  Widget _reasonChip(Key key, String label, String code) {
    final selected = _reason == code;
    return ChoiceChip(
      key: key,
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      onSelected: (_) => setState(() => _reason = code),
      selectedColor: AppColors.inventoryOkBackground,
      checkmarkColor: AppColors.inventoryOk,
      backgroundColor: AppColors.inventoryFilterBackground,
    );
  }
}

/// Keeps a typed number at or below the most the stock rules accept.
class _MaxCountFormatter extends TextInputFormatter {
  _MaxCountFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final value = int.tryParse(newValue.text);
    if (value != null && value > max) return oldValue;
    return newValue;
  }
}

// ============================================================
// MEDICINE SUMMARY
// ============================================================

class _MedicineSummary extends StatelessWidget {
  const _MedicineSummary({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inventoryProgressTrack),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MedicineImage(item: item),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  // A count that was never set is not "0 on hand".
                  item.countKnown
                      ? l10n.inventoryCurrentOnHand(
                          item.remainingQuantity,
                          inventoryUnitLabel(
                            l10n,
                            item.remainingQuantity,
                            item.unitLabel,
                          ),
                        )
                      : l10n.inventoryCountNotSet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 11,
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

class _MedicineImage extends StatelessWidget {
  const _MedicineImage({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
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
            size: 19,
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

// ============================================================
// COUNTER BUTTON
// ============================================================

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    super.key,
    required this.icon,
    required this.filled,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool filled;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: filled ? AppColors.inventoryOk : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.inventoryOk),
          ),
          child: Icon(
            icon,
            color: filled ? AppColors.surface : AppColors.inventoryOk,
            size: 22,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// QUICK OPTION
// ============================================================

class _QuickOptionChip extends StatelessWidget {
  const _QuickOptionChip({
    super.key,
    required this.option,
    required this.onTap,
  });

  final InventoryCountQuickOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.inventoryOkBackground,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_rounded,
              color: AppColors.inventoryOk,
              size: 14,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                option.label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
