import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/queued_write.dart';
import '../../core/doctors/doctor_link_diff.dart';
import '../../core/doctors/prescriber_models.dart';
import '../../core/doctors/prescriber_validator.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../models/medication.dart';
import 'doctor_form_source.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/pro_gate_widgets.dart';

/// What happened on the Add / Edit Doctor screen (returned to the list).
enum DoctorFormResult {
  added,
  updated,
  deleted,

  /// Saved on this phone only for now (offline); it is sent when the
  /// connection is back.
  savedOffline,
}

/// Add / Edit Doctor: saves to Firestore (profiles/{pid}/prescribers) and
/// links / unlinks the profile's ACTIVE medicines (medication.prescriberId).
/// Pass [existing] to edit; the screen then also offers Delete.
///
/// [source] and [profileId] are for tests (null = Firestore and the selected
/// profile).
class AddDoctorScreen extends StatefulWidget {
  const AddDoctorScreen({
    super.key,
    this.existing,
    this.source,
    this.profileId,
  });

  final Prescriber? existing;
  final DoctorFormSource? source;
  final String? profileId;

  @override
  State<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  late final DoctorFormSource _source =
      widget.source ?? FirebaseDoctorFormSource();

  bool get _isEdit => widget.existing != null;

  String? get _memberId {
    final id = widget.profileId ?? ProfileController.instance.memberId;
    return (id == null || id.isEmpty) ? null : id;
  }

  // The profile's active medicines, for the link switches.
  List<Medication> _meds = const [];
  bool _medsLoading = true;
  bool _medsFailed = false;

  /// Medication ids switched on now / linked when the screen opened.
  final Set<String> _selected = {};
  Set<String> _original = {};

  late final TextEditingController _nameController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _phoneController;
  late final TextEditingController _clinicController;
  late final TextEditingController _addressController;

  bool _isSaving = false;

  // Inline errors under the fields (null = none).
  String? _nameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();

    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _specialtyController = TextEditingController(text: e?.specialty ?? '');
    _phoneController = TextEditingController(text: e?.phone ?? '');
    _clinicController = TextEditingController(text: e?.clinic ?? '');
    _addressController = TextEditingController(text: e?.address ?? '');

    _loadMeds();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specialtyController.dispose();
    _phoneController.dispose();
    _clinicController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadMeds() async {
    final memberId = _memberId;
    if (memberId == null) {
      setState(() => _medsLoading = false);
      return;
    }
    setState(() {
      _medsLoading = true;
      _medsFailed = false;
    });
    try {
      final meds = await _source.activeMedications(memberId);
      if (!mounted) return;
      final doctorId = widget.existing?.id;
      final linked = doctorId == null
          ? <String>{}
          : meds
                .where((m) => m.prescriberId == doctorId)
                .map((m) => m.id)
                .toSet();
      setState(() {
        _meds = meds;
        _original = linked;
        _selected
          ..clear()
          ..addAll(linked);
        _medsLoading = false;
      });
    } catch (e) {
      debugPrint('AddDoctor: medicines not read — $e');
      if (!mounted) return;
      setState(() {
        _medsLoading = false;
        _medsFailed = true;
      });
    }
  }

  static String _medLabel(Medication m) {
    final strength = m.strength?.trim() ?? '';
    return strength.isEmpty ? m.name : '${m.name} $strength';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Checks the form and shows the problems under the fields. True when fine.
  bool _validate(AppLocalizations l10n) {
    final errors = PrescriberValidator.validate(
      name: _nameController.text,
      specialty: _specialtyController.text,
      phone: _phoneController.text,
      clinic: _clinicController.text,
      address: _addressController.text,
    );
    String? name;
    if (errors.contains(PrescriberError.nameMissing)) {
      name = l10n.doctorsNameRequired;
    } else if (errors.contains(PrescriberError.nameTooLong)) {
      name = l10n.doctorsErrNameTooLong;
    }
    final phone = errors.contains(PrescriberError.phoneInvalid)
        ? l10n.doctorsErrPhone
        : null;
    setState(() {
      _nameError = name;
      _phoneError = phone;
    });
    // Other fields cannot be too long: their inputs stop at the limit.
    return errors.isEmpty;
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // SAVE / DELETE
  // ============================================================

  Future<void> _saveDoctor() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context);

    final memberId = _memberId;
    if (memberId == null) {
      _showMessage(l10n.vitalsErrNoProfile);
      return;
    }
    if (!_validate(l10n)) return;

    final doctor = Prescriber(
      id: widget.existing?.id ?? '',
      name: _nameController.text,
      specialty: _specialtyController.text,
      phone: _phoneController.text,
      clinic: _clinicController.text,
      address: _addressController.text,
    );

    setState(() => _isSaving = true);

    // The plan decides first. When it cannot be read the save is tried anyway:
    // the server's rules have the last word.
    try {
      if (!await _source.canWrite(memberId)) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        await showProRequiredDialog(context);
        return;
      }
    } catch (e) {
      debugPrint('AddDoctor: plan not read — $e');
    }
    if (!mounted) return;

    var queued = false;
    String doctorId;
    try {
      if (_isEdit) {
        queued = await _source.update(memberId, doctor) == SaveOutcome.queued;
        doctorId = doctor.id;
      } else {
        final r = await _source.add(memberId, doctor);
        queued = r.outcome == SaveOutcome.queued;
        doctorId = r.id;
      }
    } catch (e) {
      debugPrint('AddDoctor: save failed — $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      if (isProDenied(e)) {
        await showProRequiredDialog(context);
      } else {
        _showMessage(l10n.doctorsSaveFailed);
      }
      return;
    }

    // Medicine links (only when the medicine list loaded properly).
    var linksFailed = false;
    if (!_medsFailed && !_medsLoading) {
      final diff = DoctorLinkDiff.compute(
        original: _original,
        selected: _selected,
      );
      if (!diff.isEmpty) {
        try {
          final o = await _source.setLinks(
            memberId,
            doctorId,
            toLink: diff.toLink,
            toUnlink: diff.toUnlink,
          );
          if (o == SaveOutcome.queued) queued = true;
        } catch (e) {
          debugPrint('AddDoctor: links failed — $e');
          linksFailed = true;
        }
      }
    }

    if (!mounted) return;
    if (linksFailed) _showMessage(l10n.doctorsLinkFailed);
    Navigator.of(context).pop(
      queued
          ? DoctorFormResult.savedOffline
          : (_isEdit ? DoctorFormResult.updated : DoctorFormResult.added),
    );
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existing;
    final memberId = _memberId;
    if (existing == null || memberId == null || _isSaving) return;
    final l10n = AppLocalizations.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.doctorsDeleteTitle),
        content: Text(l10n.doctorsDeleteBody(existing.name)),
        actions: [
          TextButton(
            key: const Key('doctor-delete-cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('doctor-delete-confirm'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.doctorsDeleteAction,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _isSaving = true);
    var queued = false;
    try {
      queued =
          await _source.delete(memberId, existing.id) == SaveOutcome.queued;
    } catch (e) {
      debugPrint('AddDoctor: delete failed — $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(l10n.doctorsDeleteFailed);
      return;
    }
    if (!mounted) return;
    Navigator.of(context)
        .pop(queued ? DoctorFormResult.savedOffline : DoctorFormResult.deleted);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    child: _buildForm(),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavigation(
          currentIndex: 0,
          onTap: _onBottomNavigationTap,
        ),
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
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('add-doctor-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  _isEdit ? l10n.doctorsEditTitle : l10n.doctorsAdd,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 35,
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
  // FORM
  // ============================================================

  Widget _sectionTitle(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    ),
  );

  Widget _buildForm() {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: 14);
    const small = SizedBox(height: 6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(l10n.doctorsDetailsSection),
        gap,
        _buildFieldLabel(l10n.doctorsFieldFullName),
        small,
        _buildTextField(
          key: 'add-doctor-name',
          controller: _nameController,
          hintText: l10n.doctorsHintFullName,
          textInputAction: TextInputAction.next,
          maxLength: PrescriberLimits.nameMax,
          errorText: _nameError,
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        gap,
        _buildFieldLabel(l10n.doctorsFieldSpecialty),
        small,
        _buildTextField(
          key: 'add-doctor-specialty',
          controller: _specialtyController,
          hintText: l10n.doctorsHintSpecialty,
          textInputAction: TextInputAction.next,
          maxLength: PrescriberLimits.specialtyMax,
        ),
        gap,
        _buildFieldLabel(l10n.doctorsFieldPhone),
        small,
        _buildTextField(
          key: 'add-doctor-phone',
          controller: _phoneController,
          hintText: l10n.doctorsHintPhone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          errorText: _phoneError,
          onChanged: (_) {
            if (_phoneError != null) setState(() => _phoneError = null);
          },
          suffixIcon: const Icon(
            Icons.phone_outlined,
            color: AppColors.primary,
            size: 20,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]')),
            LengthLimitingTextInputFormatter(30),
          ],
        ),
        gap,
        _buildFieldLabel(l10n.doctorsFieldClinicOnly),
        small,
        _buildTextField(
          key: 'add-doctor-clinic',
          controller: _clinicController,
          hintText: l10n.doctorsHintClinicOnly,
          textInputAction: TextInputAction.next,
          maxLength: PrescriberLimits.clinicMax,
        ),
        gap,
        _buildFieldLabel(l10n.doctorsFieldAddress),
        small,
        _buildTextField(
          key: 'add-doctor-address',
          controller: _addressController,
          hintText: l10n.doctorsHintAddress,
          keyboardType: TextInputType.streetAddress,
          textInputAction: TextInputAction.done,
          maxLines: 2,
          minHeight: 72,
          maxLength: PrescriberLimits.addressMax,
        ),
        const SizedBox(height: 26),
        _sectionTitle(l10n.doctorsLinkMedications),
        small,
        Text(
          l10n.doctorsLinkPrompt,
          style: const TextStyle(
            color: AppColors.textTeal,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.doctorsReplacesOtherDoctor,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10.5,
          ),
        ),
        const SizedBox(height: 8),
        _buildMedicationsCard(),
        const SizedBox(height: 20),
        _buildSaveButton(l10n),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            key: const Key('add-doctor-cancel'),
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: AppColors.textTeal,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
        if (_isEdit)
          Center(
            child: TextButton.icon(
              key: const Key('add-doctor-delete'),
              onPressed: _isSaving ? null : _confirmDelete,
              style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 18,
              ),
              label: Text(
                l10n.doctorsDeleteAction,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    return Semantics(
      button: true,
      enabled: !_isSaving,
      child: InkWell(
        key: const Key('add-doctor-save'),
        borderRadius: BorderRadius.circular(12),
        onTap: _isSaving ? null : _saveDoctor,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _isSaving
                ? AppColors.primaryDark.withValues(alpha: 0.65)
                : AppColors.primaryDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.surface,
                  ),
                )
              : Text(
                  l10n.doctorsSave,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildTextField({
    required String key,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    int maxLines = 1,
    double minHeight = 50,
    int? maxLength,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: TextField(
            key: Key(key),
            controller: controller,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onChanged: onChanged,
            inputFormatters: [
              ...?inputFormatters,
              if (maxLength != null)
                LengthLimitingTextInputFormatter(maxLength),
            ],
            maxLines: maxLines,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                color: AppColors.fieldHint,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: AppColors.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: hasError ? AppColors.error : AppColors.textTeal,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: hasError ? AppColors.error : AppColors.primary,
                  width: 1.3,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.textTeal),
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              errorText,
              key: Key('$key-error'),
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // MEDICINES
  // ============================================================

  Widget _buildMedicationsCard() {
    final l10n = AppLocalizations.of(context);

    Widget message(String text, {bool retry = false}) => Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          if (retry)
            TextButton(
              key: const Key('add-doctor-meds-retry'),
              onPressed: _loadMeds,
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              child: Text(l10n.doctorsRetry),
            ),
        ],
      ),
    );

    Widget body;
    if (_medsLoading) {
      body = const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else if (_medsFailed) {
      body = message(l10n.doctorsMedsLoadFailed, retry: true);
    } else if (_meds.isEmpty) {
      body = message(l10n.doctorsNoMeds);
    } else {
      body = Column(
        children: [
          for (int i = 0; i < _meds.length; i++) ...[
            _buildMedicationRow(_meds[i]),
            if (i != _meds.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.inputFill,
              ),
          ],
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(13),
        child: body,
      ),
    );
  }

  void _toggle(String id, bool value) {
    setState(() {
      if (value) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
  }

  Widget _buildMedicationRow(Medication med) {
    final selected = _selected.contains(med.id);
    final liquid = (med.form ?? '').toLowerCase().contains('liquid');
    final l10n = AppLocalizations.of(context);

    return Semantics(
      container: true,
      toggled: selected,
      label: _medLabel(med),
      onTap: _isSaving ? null : () => _toggle(med.id, !selected),
      child: ExcludeSemantics(
        child: InkWell(
          key: Key('add-doctor-med-${med.id}'),
          onTap: _isSaving ? null : () => _toggle(med.id, !selected),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.inputFill),
                  ),
                  child: Icon(
                    liquid
                        ? Icons.medication_liquid_outlined
                        : Icons.medication_outlined,
                    color: AppColors.textTeal,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _medLabel(med),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if ((med.form ?? '').isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          liquid ? l10n.doseFormLiquid : med.form!,
                          style: const TextStyle(
                            color: AppColors.textTeal,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  key: Key('add-doctor-switch-${med.id}'),
                  value: selected,
                  onChanged: _isSaving ? null : (v) => _toggle(med.id, v),
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primaryDark,
                  inactiveThumbColor: AppColors.surface,
                  inactiveTrackColor: AppColors.divider,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
