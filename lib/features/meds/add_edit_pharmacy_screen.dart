import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/medicine_type.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'add_edit_pharmacy_data.dart';
import 'inventory_data.dart';
import 'pharmacy_info_data.dart';

/// Saves the form; throw to show the error and keep the form open.
typedef PharmacySaver = Future<void> Function(AddEditPharmacyResult result);

/// Add / Edit Pharmacy: the name, phone and address of a pharmacy, whether it
/// is the primary one, and which medicines it supplies.
///
/// The caller gives the pharmacy to change (none = add), the medicines to
/// choose from and how many pharmacies there already are; [onSave] does the
/// saving. The screen closes only when the save worked; if it fails the
/// message is shown and the form stays.
class AddEditPharmacyScreen extends StatefulWidget {
  const AddEditPharmacyScreen({
    super.key,
    this.pharmacy,
    this.medications = const [],
    this.pharmacyCount = 0,
    required this.onSave,
  });

  /// null: add a pharmacy. Otherwise: change this one.
  final PharmacyInfoData? pharmacy;

  /// The medicines that can be linked to the pharmacy.
  final List<InventoryItem> medications;

  /// How many pharmacies the person has now. The first one is always primary.
  final int pharmacyCount;

  final PharmacySaver onSave;

  @override
  State<AddEditPharmacyScreen> createState() => _AddEditPharmacyScreenState();
}

class _AddEditPharmacyScreenState extends State<AddEditPharmacyScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  late Set<String> _selectedMedicationIds;
  late bool _isPrimary;

  bool _saving = false;

  bool get _isEdit => widget.pharmacy != null;

  /// The only (or the current) primary pharmacy cannot be switched off here:
  /// the person makes another one primary instead.
  bool get _primaryLocked =>
      _isEdit ? widget.pharmacy!.isPrimary : widget.pharmacyCount == 0;

  List<InventoryItem> get _medications => widget.medications;

  /// How many of the medicines shown are selected. (Links to medicines that
  /// are not shown, e.g. a discontinued one, are kept as they are.)
  int get _selectedShown => _medications
      .where((m) => _selectedMedicationIds.contains(m.medicationId))
      .length;

  @override
  void initState() {
    super.initState();

    final existing = widget.pharmacy;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
    _selectedMedicationIds = AddEditPharmacyData.initialSelectedMedicationIds(
      existing,
    );
    _isPrimary = _isEdit ? existing!.isPrimary : widget.pharmacyCount == 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _toggleMedication(InventoryItem item, bool selected) {
    setState(() {
      if (selected) {
        _selectedMedicationIds.add(item.medicationId);
      } else {
        _selectedMedicationIds.remove(item.medicationId);
      }
    });
  }

  // ============================================================
  // VALIDATION (the words are in the person's language)
  // ============================================================

  String? _problemText(AppLocalizations l10n, PharmacyFieldProblem? problem) {
    return switch (problem) {
      null => null,
      PharmacyFieldProblem.nameEmpty => l10n.pharmacyFormErrNameEmpty,
      PharmacyFieldProblem.nameShort => l10n.pharmacyFormErrNameShort,
      PharmacyFieldProblem.phoneEmpty => l10n.pharmacyFormErrPhoneEmpty,
      PharmacyFieldProblem.phoneShort => l10n.pharmacyFormErrPhoneShort,
    };
  }

  // ============================================================
  // SAVE
  // ============================================================

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _saving) return;

    setState(() => _saving = true);

    final address = _addressController.text.trim();

    final result = AddEditPharmacyResult(
      pharmacyId: widget.pharmacy?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: address.isEmpty ? null : address,
      linkedMedicationIds: _selectedMedicationIds.toList(),
      isPrimary: _isPrimary,
    );

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await widget.onSave(result);
    } catch (e) {
      debugPrint('Pharmacy save failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.pharmacySaveFailed} ${AppErrorText.of(l10n, e)}',
            ),
          ),
        );
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    navigator.pop(result);
  }

  void _cancel() => Navigator.of(context).pop();

  void _onBottomNavigationTap(int index) {
    // A tap on the shared bottom bar opens that main tab directly.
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
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildPharmacyForm(),
                        const SizedBox(height: 18),
                        _buildAssignmentHeader(),
                        const SizedBox(height: 12),
                        _buildMedicationAssignments(),
                        const SizedBox(height: 16),
                        _buildSharedNote(),
                        const SizedBox(height: 18),
                        _buildSaveButton(),
                        const SizedBox(height: 8),
                        _buildCancelButton(),
                      ],
                    ),
                  ),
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

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context);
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
                key: const Key('pharmacy-form-back'),
                onPressed: _cancel,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _isEdit ? l10n.pharmacyFormEditTitle : l10n.pharmacyAdd,
                  key: const Key('pharmacy-form-title'),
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
                ringWidth: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FORM
  // ============================================================

  Widget _card({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.fromLTRB(15, 15, 15, 17),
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
      child: child,
    );
  }

  Widget _buildPharmacyForm() {
    final l10n = AppLocalizations.of(context);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pharmacyFormSectionDetails.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _label(l10n.pharmacyFormName),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('pharmacy-form-name'),
            controller: _nameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            maxLength: AddEditPharmacyData.maxName,
            buildCounter: _noCounter,
            validator: (v) =>
                _problemText(l10n, AddEditPharmacyData.nameProblem(v)),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: _fieldDecoration(hintText: l10n.pharmacyFormNameHint),
          ),
          const SizedBox(height: 16),
          _label(l10n.pharmacyFormPhone),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('pharmacy-form-phone'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            maxLength: AddEditPharmacyData.maxPhone,
            buildCounter: _noCounter,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]')),
            ],
            validator: (v) =>
                _problemText(l10n, AddEditPharmacyData.phoneProblem(v)),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            decoration: _fieldDecoration(
              hintText: l10n.pharmacyFormPhoneHint,
              suffixIcon: Icons.phone_outlined,
            ),
          ),
          const SizedBox(height: 16),
          _label(l10n.pharmacyFormAddress),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('pharmacy-form-address'),
            controller: _addressController,
            minLines: 2,
            maxLines: 3,
            maxLength: AddEditPharmacyData.maxAddress,
            buildCounter: _noCounter,
            textInputAction: TextInputAction.done,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.35,
            ),
            decoration: _fieldDecoration(
              hintText: l10n.pharmacyFormAddressHint,
            ),
          ),
          const SizedBox(height: 14),
          MergeSemantics(
            child: Row(
              key: const Key('pharmacy-form-primary'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.pharmacyFormPrimary,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _primaryLocked
                            ? l10n.pharmacyFormPrimaryLocked
                            : l10n.pharmacyFormPrimaryHelp,
                        style: const TextStyle(
                          color: AppColors.formSubtitle,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: _isPrimary,
                  onChanged: _primaryLocked || _saving
                      ? null
                      : (v) => setState(() => _isPrimary = v),
                  activeTrackColor: AppColors.inventoryOk,
                  activeThumbColor: AppColors.surface,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// No "12/120" counter under the fields (the limit is still enforced).
  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  Widget _label(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    IconData? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.fieldHint, fontSize: 13),
      filled: true,
      fillColor: AppColors.inventoryFilterBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      suffixIcon: suffixIcon == null
          ? null
          : Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.inventoryOkBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(suffixIcon, color: AppColors.inventoryOk, size: 19),
            ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.formAccent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.inventoryLow),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.inventoryLow),
      ),
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        color: AppColors.inventoryLow,
        fontSize: 12,
        height: 1.2,
      ),
    );
  }

  // ============================================================
  // MEDICINES
  // ============================================================

  Widget _buildAssignmentHeader() {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.pharmacyFormLinkTitle.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n.pharmacyFormLinkHelp,
                style: const TextStyle(
                  color: AppColors.formAccent,
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            l10n.pharmacyFormSelectedCount(_selectedShown),
            key: const Key('pharmacy-form-count'),
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.inventoryOk,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicationAssignments() {
    final l10n = AppLocalizations.of(context);
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: _medications.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: Text(
                  l10n.pharmacyFormNoMedicines,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.formSubtitle,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < _medications.length; i++) ...[
                  _medicationAssignmentRow(_medications[i]),
                  if (i != _medications.length - 1)
                    const Divider(
                      height: 1,
                      color: AppColors.inventoryProgressTrack,
                    ),
                ],
              ],
            ),
    );
  }

  Widget _medicationAssignmentRow(InventoryItem item) {
    final l10n = AppLocalizations.of(context);
    final selected = _selectedMedicationIds.contains(item.medicationId);

    // The whole row is the switch: the name is what a screen reader says.
    return MergeSemantics(
      child: InkWell(
        key: Key('pharmacy-form-med-${item.medicationId}'),
        onTap: _saving ? null : () => _toggleMedication(item, !selected),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              _medicineImage(item),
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
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: selected,
                onChanged: _saving
                    ? null
                    : (value) => _toggleMedication(item, value),
                activeTrackColor: AppColors.inventoryOk,
                activeThumbColor: AppColors.surface,
                inactiveTrackColor: AppColors.inventoryProgressTrack,
                inactiveThumbColor: AppColors.surface,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _medicineImage(InventoryItem item) {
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
            color: AppColors.formAccent,
            size: 22,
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
  // WHO SEES IT
  // ============================================================

  Widget _buildSharedNote() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inventorySyncBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.group_outlined,
            color: AppColors.formAccent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.pharmacyFormSharedNote,
              style: const TextStyle(
                color: AppColors.formSubtitle,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SAVE / CANCEL
  // ============================================================

  Widget _buildSaveButton() {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        key: const Key('pharmacy-form-save'),
        onPressed: _saving ? null : _save,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.inventoryOk,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.inventoryOkBackground,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: _saving
            ? const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              )
            : const Icon(Icons.check_circle_outline_rounded, size: 20),
        label: Text(
          _saving ? l10n.pharmacyFormSaving : l10n.pharmacyFormSave,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      key: const Key('pharmacy-form-cancel'),
      onPressed: _saving ? null : _cancel,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.formAccent,
        minimumSize: const Size(80, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      child: Text(
        l10n.cancel,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
