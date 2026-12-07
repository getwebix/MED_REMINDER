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
/// given) and the screen closes with the new medicine's id.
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
    super.dispose();
  }

  void _fillFromDrug(Drug drug) {
    _fields.name.text = drug.name;
    _fields.strength.text = drug.strength ?? '';
    _fields.form.text = drug.doseForm ?? '';
    _source = MedicationSource.search;
    _rxcui = drug.rxcui;
    _pickedName = drug.name;
  }

  void _fillFromScan(MedicationScanResult scan) {
    // "Enter manually" on the scanner: nothing was read, keep what is typed.
    if (scan.drugName.isEmpty) return;
    _fields.name.text = scan.drugName;
    _fields.strength.text = scan.strength;
    _fields.form.text = scan.doseForm;
    _fields.instructions.text = scan.directions;
    _source = MedicationSource.scan;
    _rxcui = scan.matchedDrug?.rxcui;
    _pickedName = scan.drugName;
  }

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
    if (_schedule == null) {
      _showError(l10n.medFormScheduleRequired);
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
        strength: MedicationFormControllers.textOrNull(_fields.strength),
        form: MedicationFormControllers.textOrNull(_fields.form),
        doseAmount: _fields.doseAmountValue,
        doseUnit: MedicationFormControllers.textOrNull(_fields.doseUnit),
        instructions: MedicationFormControllers.textOrNull(
          _fields.instructions,
        ),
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
        Navigator.of(context).pop(medId);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.addMedTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              key: const Key('med-form-save'),
              onPressed: _saveMedication,
              child: Text(
                l10n.medFormSave,
                style: const TextStyle(
                  color: AppColors.formAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MedicationSourceBadge(source: _source),
                const SizedBox(height: 16),
                MedicationDrugSection(
                  controllers: _fields,
                  onSearch: _searchDrug,
                  onScan: _scanLabel,
                ),
                const SizedBox(height: 20),
                MedicationDoseSection(controllers: _fields),
                const SizedBox(height: 20),
                _stockSection(l10n),
                const SizedBox(height: 20),
                MedicationInstructionsSection(controllers: _fields),
                const SizedBox(height: 20),
                MedicationScheduleSection(
                  schedule: _schedule,
                  onTap: _pickSchedule,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stockSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicationFormHeading(l10n.addMedStockTitle),
        const SizedBox(height: 8),
        MedicationTextField(
          fieldKey: const Key('add-med-stock'),
          controller: _stock,
          label: l10n.addMedStockLabel,
          hint: l10n.addMedStockHint,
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
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
