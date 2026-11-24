import 'package:flutter/material.dart';

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../models/medication.dart';
import '../../models/schedule.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/medication_repository.dart';
import 'medication_form.dart';
import 'schedule_picker_screen.dart';

/// Edit Medication: changes the details and the schedule of a medicine.
///
/// The details are filled from the medicine (passed in, or read when only its
/// id is given). Which medicine it is (its catalog id), where it came from,
/// its status and its stock cannot be edited here: to change the medicine,
/// discontinue it and add a new one. Clearing a field really clears it.
class EditMedicationScreen extends StatefulWidget {
  final String profileId;
  final String medicationId;

  /// The medicine, when it is already loaded (saves a read).
  final Medication? medication;

  const EditMedicationScreen({
    super.key,
    required this.profileId,
    required this.medicationId,
    this.medication,
    this.loadMedication,
    this.updateMedication,
    this.uidProvider,
  });

  /// Test seams (null = Firestore and the signed-in user).
  @visibleForTesting
  final Future<Medication?> Function(String profileId, String medicationId)?
  loadMedication;
  @visibleForTesting
  final Future<void> Function(Medication medication)? updateMedication;
  @visibleForTesting
  final String? Function()? uidProvider;

  @override
  State<EditMedicationScreen> createState() => _EditMedicationScreenState();
}

class _EditMedicationScreenState extends State<EditMedicationScreen> {
  final _fields = MedicationFormControllers();

  Schedule? _schedule;
  bool _loading = false;
  bool _saving = false;
  Object? _loadError;
  Medication? _medication;

  @override
  void initState() {
    super.initState();
    final given = widget.medication;
    if (given != null) {
      _medication = given;
      _fill(given);
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final read =
          widget.loadMedication ??
          (profileId, medicationId) => MedicationRepository.instance
              .getMedication(profileId: profileId, medicationId: medicationId);
      final med = await read(widget.profileId, widget.medicationId);
      if (!mounted) return;

      if (med == null) {
        final l10n = AppLocalizations.of(context);
        _showError(l10n.medFormNotFound);
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _medication = med;
        _loading = false;
      });
      _fill(med);
    } catch (e) {
      debugPrint('Edit medication: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = e;
      });
    }
  }

  void _fill(Medication med) {
    _fields.name.text = med.name;
    _fields.strength.text = med.strength ?? '';
    _fields.form.text = med.form ?? '';
    _fields.setDoseAmount(med.doseAmount);
    _fields.doseUnit.text = med.doseUnit ?? '';
    _fields.instructions.text = med.instructions ?? '';
    _schedule = med.schedule;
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

  Future<void> _saveChanges() async {
    final current = _medication;
    if (current == null) return;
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

    setState(() => _saving = true);

    try {
      final userId =
          (widget.uidProvider ?? () => AuthRepository.instance.currentUid)() ??
          'unknown';

      // The details exactly as typed: an emptied field is cleared.
      final updated = current.edited(
        name: name,
        strength: MedicationFormControllers.textOrNull(_fields.strength),
        form: MedicationFormControllers.textOrNull(_fields.form),
        doseAmount: _fields.doseAmountValue,
        doseUnit: MedicationFormControllers.textOrNull(_fields.doseUnit),
        instructions: MedicationFormControllers.textOrNull(
          _fields.instructions,
        ),
        schedule: _schedule!,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      final outcome = await queuedWrite(
        () =>
            widget.updateMedication?.call(updated) ??
            MedicationRepository.instance.updateMedication(
              profileId: widget.profileId,
              medication: updated,
            ),
      );

      if (mounted) {
        final text = outcome == SaveOutcome.queued
            ? '${l10n.medFormUpdated}\n${l10n.savedQueuedNotice}'
            : l10n.medFormUpdated;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(text)));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) _showError(AppErrorText.of(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
  }

  AppBar _appBar(AppLocalizations l10n, {List<Widget>? actions}) {
    return AppBar(
      title: Text(l10n.medFormEditTitle),
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      actions: actions,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar(l10n),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_medication == null) {
      final error = _loadError;
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: _appBar(l10n),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error == null ? '' : AppErrorText.of(l10n, error),
                  key: const Key('med-edit-load-error'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                TextButton(
                  key: const Key('med-edit-retry'),
                  onPressed: _load,
                  child: Text(l10n.appErrorRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(
        l10n,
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
              onPressed: _saveChanges,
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
                _note(l10n),
                const SizedBox(height: 16),
                MedicationDrugSection(controllers: _fields),
                const SizedBox(height: 20),
                MedicationDoseSection(controllers: _fields),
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

  Widget _note(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.medFormEditNote,
              key: const Key('med-edit-note'),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
