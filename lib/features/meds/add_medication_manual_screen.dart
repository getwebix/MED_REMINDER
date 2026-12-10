import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../models/drug.dart';
import '../../models/medication.dart';
import '../../models/medication_scan_result.dart';
import '../../models/schedule.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/firebase_inventory_repository.dart';
import '../../repositories/medication_repository.dart';
import '../../core/pill_color.dart';
import 'add_medication_details_parts.dart';
import 'add_medication_search_screen.dart';
import 'medication_form.dart';
import 'medicine_safety_check.dart';
import 'scan_label_screen.dart';
import 'schedule_picker_screen.dart';

/// Add Medication, the details form: name, strength and form, the dose, how
/// many the person has, directions and the schedule.
///
/// It can start empty (typing the medicine in), or filled from a catalog
/// search ([preselectedDrug]) or a label scan ([scanResult]); the search and
/// scan icons beside "Medicine" fill it again. The medicine is saved with the
/// catalog id (`rxcui`) only while the name is still the one that was picked;
/// if the name is changed by hand it is saved as a manual entry.
///
/// On save the medicine is created (and its first stock count, if one was
/// given) and the screen closes with the new medicine's id (empty when the
/// save was queued before the id came back).
class AddMedicationManualScreen extends StatefulWidget {
  final String profileId;

  /// A medicine picked from the catalog search (optional).
  final Drug? preselectedDrug;

  /// The result of a label scan (optional).
  final MedicationScanResult? scanResult;

  const AddMedicationManualScreen({
    super.key,
    required this.profileId,
    this.preselectedDrug,
    this.scanResult,
    this.initialSchedule,
    this.onCreate,
    this.uidProvider,
    this.onSetStock,
    this.activeMedicineNames,
    this.allergenNames,
  });

  /// Test seams (null = the real schedule picker, repository and auth).
  @visibleForTesting
  final Schedule? initialSchedule;
  @visibleForTesting
  final Future<String> Function(Medication medication)? onCreate;
  @visibleForTesting
  final String? Function()? uidProvider;

  /// Saves the first stock count of the new medicine (profile, medicine,
  /// count). Null = the real inventory repository.
  @visibleForTesting
  final Future<void> Function(String profileId, String medicationId, int count)?
  onSetStock;

  /// The medicines the profile takes now, for the safety check (null =
  /// Firestore).
  @visibleForTesting
  final ActiveMedicineNames? activeMedicineNames;

  /// The allergies of the profile, for the allergy check (null = Firestore).
  @visibleForTesting
  final AllergenNames? allergenNames;

  /// The largest count the stock rules accept.
  static const int maxStock = 100000;

  @override
  State<AddMedicationManualScreen> createState() =>
      _AddMedicationManualScreenState();
}

class _AddMedicationManualScreenState extends State<AddMedicationManualScreen> {
  final _fields = MedicationFormControllers();
  final _stock = TextEditingController();

  /// The strength is typed as an amount and a unit ("500" + "mg").
  final _strengthAmount = TextEditingController();
  String? _strengthUnit;

  PillColor? _color;

  /// Other names of the catalog medicine that was picked (brand names).
  List<String> _synonyms = const [];

  Schedule? _schedule;
  bool _saving = false;

  MedicationSource _source = MedicationSource.manual;

  /// The catalog id of the medicine that was picked, and the name it had when
  /// it was picked (the id is only kept while the name is unchanged).
  String? _rxcui;
  String? _pickedName;

  @override
  void initState() {
    super.initState();
    _schedule = widget.initialSchedule;

    final drug = widget.preselectedDrug;
    final scan = widget.scanResult;
    if (drug != null) {
      _fillFromDrug(drug);
    } else if (scan != null) {
      _fillFromScan(scan);
    }
  }

  @override
  void dispose() {
    _fields.dispose();
    _stock.dispose();
    _strengthAmount.dispose();
    super.dispose();
  }

  void _fillFromDrug(Drug drug) {
    _fields.name.text = drug.name;
    _setStrength(drug.strength);
    _fields.form.text = drug.doseForm ?? '';
    _source = MedicationSource.search;
    _rxcui = drug.rxcui;
    _pickedName = drug.name;
    _synonyms = drug.synonyms;
  }

  void _fillFromScan(MedicationScanResult scan) {
    // "Enter manually" on the scanner: nothing was read, keep what is typed.
    if (scan.drugName.isEmpty) return;
    _fields.name.text = scan.drugName;
    _setStrength(scan.strength);
    _fields.form.text = scan.doseForm;
    _fields.instructions.text = scan.directions;
    _source = MedicationSource.scan;
    _rxcui = scan.matchedDrug?.rxcui;
    _pickedName = scan.drugName;
    _synonyms = scan.matchedDrug?.synonyms ?? const [];
  }

  void _setStrength(String? strength) {
    final (amount, unit) = splitStrength(strength);
    _strengthAmount.text = amount;
    _strengthUnit = unit;
  }

  /// Still the catalog medicine that was picked (the name was not changed).
  bool get _inCatalog =>
      _rxcui != null && _fields.name.text.trim() == _pickedName;

  Future<void> _pickSchedule() async {
    final result = await Navigator.push<Schedule>(
      context,
      MaterialPageRoute(
        builder: (_) => SchedulePickerScreen(initialSchedule: _schedule),
      ),
    );
    if (result != null) setState(() => _schedule = result);
  }

  Future<void> _searchDrug() async {
    final drug = await Navigator.push<Drug>(
      context,
      MaterialPageRoute(builder: (_) => const AddMedicationSearchScreen()),
    );
    if (drug != null) setState(() => _fillFromDrug(drug));
  }

  Future<void> _scanLabel() async {
    final result = await Navigator.push<MedicationScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const ScanLabelScreen()),
    );
    if (result != null) setState(() => _fillFromScan(result));
  }

  // ============================================================
  // SAVE
  // ============================================================

  Future<void> _saveMedication() async {
    final l10n = AppLocalizations.of(context);
    final name = _fields.name.text.trim();

    if (name.isEmpty) {
      _showError(l10n.medFormNameRequired);
      return;
    }
    if (_fields.doseAmountInvalid) {
      _showError(l10n.medFormAmountInvalid);
      return;
    }

    // In stock (optional): empty means "not told", 0 means "I have none".
    final stockText = _stock.text.trim();
    final stock = stockText.isEmpty ? null : int.tryParse(stockText);
    if (stock != null && stock > AddMedicationManualScreen.maxStock) {
      _showError(l10n.addMedStockTooBig);
      return;
    }

    // "Continue to Schedule": the schedule is the next step.
    if (_schedule == null) {
      await _pickSchedule();
      if (!mounted || _schedule == null) return;
    }

    // A medicine picked from the catalog was checked when it was picked; one
    // that was scanned or typed (or whose name was changed) is checked now.
    if (name != widget.preselectedDrug?.name) {
      setState(() => _saving = true);
      final ok = await runMedicineSafetyCheck(
        context,
        profileId: widget.profileId,
        drugName: name,
        read: widget.activeMedicineNames,
        allergens: widget.allergenNames,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => _saving = false);
        return;
      }
    }

    setState(() => _saving = true);

    try {
      final userId =
          (widget.uidProvider ??
              () => AuthRepository.instance.currentUser?.uid)() ??
          'unknown';
      final now = DateTime.now();

      // Still the medicine that was picked? Then it keeps its catalog id.
      final fromCatalog = _rxcui != null && name == _pickedName;

      final medication = Medication(
        id: '',
        profileId: widget.profileId,
        name: name,
        strength: joinStrength(_strengthAmount.text, _strengthUnit),
        form: MedicationFormControllers.textOrNull(_fields.form),
        doseAmount: _fields.doseAmountValue,
        doseUnit: MedicationFormControllers.textOrNull(_fields.doseUnit),
        instructions: MedicationFormControllers.textOrNull(
          _fields.instructions,
        ),
        color: _color?.name,
        rxcui: fromCatalog ? _rxcui : null,
        status: MedicationStatus.active,
        lowStockDays: 7,
        source: fromCatalog || _source == MedicationSource.scan
            ? _source
            : MedicationSource.manual,
        schedule: _schedule!,
        createdAt: now,
        createdBy: userId,
        updatedAt: now,
        updatedBy: userId,
      );

      String? medId;
      var stockFailed = false;
      final outcome = await queuedWrite(() async {
        medId =
            await (widget.onCreate?.call(medication) ??
                MedicationRepository.instance.createMedication(
                  profileId: widget.profileId,
                  medication: medication,
                ));

        // The rules do not take a stock count on create: the first count is
        // its own write right after (reason "initial_setup"). If only this
        // fails the medicine is still saved: say so, do not lose it.
        if (stock != null && medId != null) {
          try {
            await (widget.onSetStock ?? _saveInitialStock)(
              widget.profileId,
              medId!,
              stock,
            );
          } catch (_) {
            stockFailed = true;
          }
        }
      });

      if (mounted) {
        final text = stockFailed
            ? l10n.addMedStockSaveFailed
            : outcome == SaveOutcome.queued
            ? '${l10n.medFormSaved}\n${l10n.savedQueuedNotice}'
            : l10n.medFormSaved;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(text)));
        // Empty when the save was queued (offline / slow) before the new
        // id came back: it is still saved, and the screen still closes.
        Navigator.of(context).pop(medId ?? '');
      }
    } catch (e) {
      if (mounted) _showError(AppErrorText.of(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveInitialStock(
    String profileId,
    String medicationId,
    int count,
  ) {
    return FirebaseInventoryRepository.instance.adjustQuantity(
      memberId: profileId,
      medicationId: medicationId,
      delta: count,
      reason: 'initial_setup',
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  static const _sectionGap = SizedBox(height: 14);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSchedule = _schedule != null;

    return Scaffold(
      backgroundColor: AddMedColors.background,
      body: Column(
        children: [
          AddMedHeader(
            title: l10n.addMedTitle,
            step: hasSchedule ? l10n.addMedStepReview : l10n.addMedStepDetails,
            progress: hasSchedule ? 1 : 2 / 3,
            inCatalog: _inCatalog,
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.addMedDetailsSection.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: AddMedColors.navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _nameField(l10n),
                      _sectionGap,
                      _strengthField(l10n),
                      _sectionGap,
                      _formField(l10n),
                      _sectionGap,
                      _colorField(l10n),
                      _sectionGap,
                      _doseField(l10n),
                      _sectionGap,
                      _stockSection(l10n),
                      _sectionGap,
                      AddMedLabel(
                        l10n.medFormInstructions,
                        note: l10n.addMedOptional,
                      ),
                      AddMedInput(
                        controller: _fields.instructions,
                        hint: l10n.addMedInstructionsHint,
                        maxLines: 3,
                        bold: false,
                      ),
                      if (hasSchedule) ...[
                        _sectionGap,
                        MedicationScheduleSection(
                          schedule: _schedule,
                          onTap: _pickSchedule,
                        ),
                      ],
                      const SizedBox(height: 16),
                      const AddMedSafetyNotice(),
                      const SizedBox(height: 20),
                      _saveButton(l10n, hasSchedule),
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

  Widget _nameField(AppLocalizations l10n) {
    final names = _synonyms
        .where((n) => n.trim().isNotEmpty && n != _pickedName)
        .take(3)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.addMedNameLabel, required: true),
        AddMedInput(
          fieldKey: const Key('med-form-name'),
          controller: _fields.name,
          hint: l10n.schedExample('Metformin'),
          onChanged: (_) => setState(() {}),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AddMedFieldIcon(
                key: const Key('med-form-scan'),
                icon: Icons.document_scanner_outlined,
                tooltip: l10n.addMedScanLabel,
                onPressed: _scanLabel,
              ),
              AddMedFieldIcon(
                key: const Key('med-form-search'),
                icon: Icons.search,
                tooltip: l10n.medFormSearchTooltip,
                onPressed: _searchDrug,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        if (_inCatalog) ...[
          const SizedBox(height: 6),
          Row(
            key: const Key('add-med-catalog-match'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.check, size: 13, color: AddMedColors.green),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  names.isEmpty
                      ? l10n.addMedCatalogMatch
                      : '${l10n.addMedCatalogMatch} · '
                            '${l10n.addMedAlsoKnownAs(names.join(', '))}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AddMedColors.green,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _strengthField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.medFormStrength),
        Row(
          children: [
            Expanded(
              child: AddMedInput(
                fieldKey: const Key('add-med-strength'),
                controller: _strengthAmount,
                hint: l10n.schedExample('500'),
                keyboardType: TextInputType.text,
              ),
            ),
            const SizedBox(width: 10),
            StrengthUnitButton(
              unit: _strengthUnit,
              onSelected: (u) => setState(() => _strengthUnit = u),
            ),
          ],
        ),
        const SizedBox(height: 2),
        StrengthUnitChips(
          unit: _strengthUnit,
          onChanged: (u) => setState(() => _strengthUnit = u),
        ),
      ],
    );
  }

  Widget _formField(AppLocalizations l10n) {
    final tile = formTileOf(_fields.form.text);
    final other = _fields.form.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.addMedFormTitle),
        MedicationFormGrid(
          selected: tile,
          onChanged: (type) =>
              setState(() => _fields.form.text = formValueOf(type)),
        ),
        // A form from the catalog or a label that is none of the tiles
        // ("Inhaler") is kept as it is, and shown.
        if (tile == null && other.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            '${l10n.medFormForm}: $other',
            key: const Key('add-med-form-other'),
            style: const TextStyle(fontSize: 12, color: AddMedColors.teal),
          ),
        ],
      ],
    );
  }

  Widget _colorField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.addMedColorTitle, note: _color?.label(l10n)),
        PillColorRow(
          selected: _color,
          onChanged: (c) => setState(() => _color = c),
        ),
      ],
    );
  }

  Widget _doseField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.medFormDose, note: l10n.addMedOptional),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: AddMedInput(
                fieldKey: const Key('med-form-amount'),
                controller: _fields.doseAmount,
                hint: l10n.schedExample('1'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: AddMedInput(
                fieldKey: const Key('med-form-unit'),
                controller: _fields.doseUnit,
                hint: l10n.schedExample(l10n.medFormExampleUnit),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _saveButton(AppLocalizations l10n, bool hasSchedule) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        key: const Key('med-form-save'),
        onPressed: _saving ? null : _saveMedication,
        style: ElevatedButton.styleFrom(
          backgroundColor: AddMedColors.navy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AddMedColors.navy.withValues(alpha: 0.6),
          elevation: 6,
          shadowColor: const Color(0x40053F5C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _saving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      hasSchedule
                          ? l10n.addMedSaveMedicine
                          : l10n.addMedContinueSchedule,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_back
                        : Icons.arrow_forward,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _stockSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddMedLabel(l10n.addMedStockTitle, note: l10n.addMedOptional),
        AddMedInput(
          fieldKey: const Key('add-med-stock'),
          controller: _stock,
          hint: l10n.addMedStockLabel,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.addMedStockHelp,
          style: const TextStyle(
            fontSize: 12,
            height: 1.35,
            color: AddMedColors.teal,
          ),
        ),
      ],
    );
  }
}
