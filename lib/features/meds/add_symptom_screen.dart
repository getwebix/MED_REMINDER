import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/queued_write.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/vitals/symptom_entry.dart';
import '../../core/vitals/symptom_validator.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../models/medication.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'add_symptom_source.dart';

/// Add Symptom: a form to record a side effect of the selected profile: the
/// symptom (typed or from a suggestion), when it happened (now, or a time
/// before now), how strong it was (1 to 5), the medicine it may be linked to,
/// and an optional note (250 characters).
///
/// Saving goes through [AddSymptomSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile selected in the app.
class AddSymptomScreen extends StatefulWidget {
  const AddSymptomScreen({super.key, this.source, this.profileId, this.clock});

  /// Where the medicines come from and the symptom goes to (null = Firestore).
  final AddSymptomSource? source;

  /// The profile it is saved for (null = the selected profile).
  final String? profileId;

  /// Test seam: the current time (null = the real clock).
  @visibleForTesting
  final DateTime Function()? clock;

  @override
  State<AddSymptomScreen> createState() => _AddSymptomScreenState();
}

class _AddSymptomScreenState extends State<AddSymptomScreen> {
  late final AddSymptomSource _source =
      widget.source ?? FirebaseAddSymptomSource();

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  /// Where the slider's five steps sit along the track.
  static const Map<int, double> _severityFill = {
    1: 0.10,
    2: 0.35,
    3: 0.60,
    4: 0.80,
    5: 1.00,
  };

  late final TextEditingController _symptomController;
  late final TextEditingController _notesController;

  /// The suggestion chip that matches the text, if any.
  String _selectedChip = '';
  int _severity = 3;
  int _notesLength = 0;

  /// Active medications of the selected profile (real data) and the one the
  /// symptom is linked to. The link is optional, so null is a valid choice.
  List<Medication> _medications = const [];
  Medication? _selectedMedication;

  bool _saving = false;

  /// The medicines could not be read (the link is optional, but the person is
  /// told instead of seeing "no medications").
  bool _medsFailed = false;

  /// When the symptom happened; null = at the moment of saving.
  DateTime? _occurredAt;

  /// The name was left empty when the person tried to save.
  bool _nameMissing = false;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();

    _symptomController = TextEditingController();
    _notesController = TextEditingController();

    _loadMedications();
  }

  @override
  void dispose() {
    _symptomController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // ============================================================
  // SEVERITY HELPERS
  // ============================================================

  String _severityName(AppLocalizations l10n) {
    switch (_severity) {
      case 1:
        return l10n.addSymptomSev1;
      case 2:
        return l10n.addSymptomSev2;
      case 4:
        return l10n.addSymptomSev4;
      case 5:
        return l10n.addSymptomSev5;
      default:
        return l10n.addSymptomSev3;
    }
  }

  IconData get _severityIcon {
    switch (_severity) {
      case 1:
        return Icons.sentiment_satisfied_alt_rounded;
      case 2:
        return Icons.sentiment_neutral_rounded;
      case 3:
        return Icons.speed_rounded;
      case 4:
        return Icons.warning_amber_rounded;
      case 5:
        return Icons.error;
      default:
        return Icons.speed_rounded;
    }
  }

  /// Slider thumb/fill position (10% to 100%).
  double get _severityFillPercent => _severityFill[_severity] ?? 0.60;

  /// Picks the nearest of the five steps for a drag or tap position.
  void _handleSliderTouch(double dx, double width) {
    if (width <= 0) return;

    final ratio = (dx / width).clamp(0.0, 1.0);

    int nearest = 1;
    var bestDistance = double.infinity;

    _severityFill.forEach((level, fill) {
      final distance = (fill - ratio).abs();

      if (distance < bestDistance) {
        bestDistance = distance;
        nearest = level;
      }
    });

    if (nearest != _severity) {
      setState(() => _severity = nearest);
    }
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // SAVE + TOAST
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadMedications() async {
    final memberId = _profileId;
    if (memberId == null || memberId.isEmpty) return;

    try {
      final meds = List.of(await _source.activeMedications(memberId));
      meds.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (!mounted) return;
      setState(() {
        _medications = meds;
        _medsFailed = false;
      });
    } catch (e) {
      // The link is optional: the screen still works without the list.
      debugPrint('Add symptom: could not load medications — $e');
      if (mounted) setState(() => _medsFailed = true);
    }
  }

  Future<void> _saveSymptom() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);

    final symptom = _symptomController.text.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final note = _notesController.text.trim();
    final now = _now;
    // A time in the future is not possible: the most recent is "now".
    final chosen = _occurredAt;
    final occurredAt = chosen == null || chosen.isAfter(now) ? now : chosen;

    final check = SymptomValidator.validate(
      name: symptom,
      severity: _severity,
      notes: note,
      occurredAt: occurredAt,
      now: now,
    );
    if (!check.isValid) {
      switch (check.error!) {
        case SymptomError.nameEmpty:
          setState(() => _nameMissing = true);
        case SymptomError.nameTooLong:
          _showMessage(
            l10n.symptomErrNameTooLong(SymptomValidator.maxNameLength),
          );
        case SymptomError.notesTooLong:
          _showMessage(
            l10n.symptomErrNotesTooLong(SymptomValidator.maxNotesLength),
          );
        case SymptomError.severityOutOfRange:
        case SymptomError.timeInFuture:
          _showMessage(l10n.symptomSaveFailed);
      }
      return;
    }

    final memberId = _profileId;
    if (memberId == null || memberId.isEmpty) {
      _showMessage(l10n.vitalsErrNoProfile);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final medicine = _selectedMedication;

    setState(() => _saving = true);
    try {
      final outcome = await queuedWrite(
        () => _source.add(
          memberId,
          SymptomEntry(
            symptom: symptom,
            severity: _severity,
            medicationId: medicine?.id,
            occurredAt: occurredAt,
            notes: note.isEmpty ? null : note,
          ),
        ),
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              outcome == SaveOutcome.queued
                  ? l10n.savedQueuedNotice
                  : medicine == null
                  ? l10n.symptomRecorded
                  : l10n.symptomRecordedFor(medicine.name),
            ),
          ),
        );
      if (mounted) navigator.pop(true);
    } on AppException catch (e) {
      debugPrint('Add symptom: save failed (${e.type}) — ${e.message}');
      if (mounted) {
        _showMessage(
          e.type == AppExceptionType.permission
              ? l10n.symptomSavePermission
              : l10n.symptomSaveFailed,
        );
      }
    } catch (e) {
      debugPrint('Add symptom: save failed — $e');
      if (mounted) _showMessage(l10n.symptomSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ============================================================
  // WHEN IT HAPPENED
  // ============================================================

  /// "Today, 9:41 AM", "Yesterday, 9:41 AM" or "Mon, Dec 7, 9:41 AM".
  String _whenText(AppLocalizations l10n, DateTime when) {
    final locale = Localizations.localeOf(context).toString();
    final now = _now;
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(when.year, when.month, when.day);
    final time = DateFormat.jm(locale).format(when);
    final difference = today.difference(day).inDays;
    if (difference == 0) return l10n.sideEffectsToday(time);
    if (difference == 1) return l10n.sideEffectsYesterday(time);
    return '${DateFormat.MMMEd(locale).format(when)}, $time';
  }

  /// The day, then the time. Neither can be after now.
  Future<void> _pickWhen() async {
    final now = _now;
    final current = _occurredAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    var picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (picked.isAfter(now)) picked = now;
    setState(() => _occurredAt = picked);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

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
                child: _buildContent(),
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

  // ============================================================
  // DARK HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
          child: Row(
            children: [
              IconButton(
                key: const Key('add-symptom-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () {
                  Navigator.of(context).maybePop();
                },
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),

              const SizedBox(width: 4),

              Expanded(
                child: Text(
                  AppLocalizations.of(context).addSymptomTitle,
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 20,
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
  // CONTENT
  // ============================================================

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildContextRow(),

          const SizedBox(height: 16),

          _buildSymptomSection(),

          const SizedBox(height: 16),

          _buildSeveritySection(),

          const SizedBox(height: 16),

          _buildMedicationSection(),

          const SizedBox(height: 16),

          _buildNotesSection(),

          const SizedBox(height: 16),

          _buildActionButtons(),
        ],
      ),
    );
  }

  // ============================================================
  // WHEN IT HAPPENED
  // ============================================================

  Widget _buildContextRow() {
    final l10n = AppLocalizations.of(context);

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Semantics(
        button: true,
        child: InkWell(
          key: const Key('add-symptom-when'),
          borderRadius: BorderRadius.circular(10),
          onTap: _pickWhen,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.textTeal,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _whenText(l10n, _occurredAt ?? _now),
                    key: const Key('add-symptom-when-text'),
                    style: const TextStyle(
                      color: AppColors.textTeal,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.edit_outlined,
                  size: 14,
                  color: AppColors.textTeal,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION LABEL
  // ============================================================

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }

  // ============================================================
  // SECTION 1: SYMPTOM NAME (input + suggestion chips)
  // ============================================================

  List<String> _suggestions(AppLocalizations l10n) => [
    l10n.symptomChipNausea,
    l10n.symptomChipHeadache,
    l10n.symptomChipDizziness,
    l10n.symptomChipFatigue,
    l10n.symptomChipStomach,
  ];

  Widget _buildSymptomSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(AppLocalizations.of(context).addSymptomNameLabel),

        const SizedBox(height: 8),

        _buildSymptomInput(),

        if (_nameMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              AppLocalizations.of(context).symptomErrNameEmpty,
              key: const Key('add-symptom-name-error'),
              style: const TextStyle(
                color: AppColors.symptomSevere,
                fontSize: 12,
              ),
            ),
          ),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in _suggestions(AppLocalizations.of(context)))
              _buildSuggestionChip(suggestion),
          ],
        ),
      ],
    );
  }

  Widget _buildSymptomInput() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        key: const Key('add-symptom-name'),
        controller: _symptomController,
        maxLength: SymptomValidator.maxNameLength,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: AppLocalizations.of(context).addSymptomNameHint,
          hintStyle: const TextStyle(
            color: AppColors.fieldHint,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: AppColors.textTeal,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 18,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
        onChanged: (value) {
          final trimmed = value.trim();

          setState(() {
            _nameMissing = false;
            if (trimmed != _selectedChip) _selectedChip = '';
          });
        },
      ),
    );
  }

  Widget _buildSuggestionChip(String label) {
    final selected = _selectedChip == label;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key('add-symptom-chip-$label'),
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          setState(() {
            _selectedChip = label;
            _nameMissing = false;
            _symptomController.text = label;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.formAccent : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppColors.surface : AppColors.textTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION 2 — SEVERITY LEVEL (badge + slider card + pill)
  // ============================================================

  Widget _buildSeveritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _sectionLabel(
                AppLocalizations.of(context).addSymptomSeverityLabel,
              ),
            ),

            const SizedBox(width: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.cardFill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                AppLocalizations.of(context).addSymptomLevel(_severity),
                maxLines: 1,
                style: const TextStyle(
                  color: AppColors.textTeal,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        _buildSeverityCard(),
      ],
    );
  }

  Widget _buildSeverityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _SeverityDot(color: AppColors.symptomMildDot),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context).sideEffectSeverityMild,
                    style: TextStyle(
                      color: AppColors.symptomMild,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).sideEffectSeveritySevere,
                    style: TextStyle(
                      color: AppColors.symptomSevere,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const _SeverityDot(color: AppColors.symptomSevere),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          _buildSeveritySlider(),

          const SizedBox(height: 10),

          _buildSeverityStatusPill(),
        ],
      ),
    );
  }

  // ============================================================
  // DISCRETE SLIDER — 5 steps, tap/drag se value change
  // ============================================================

  Widget _buildSeveritySlider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final thumbCenter = width * _severityFillPercent;

        final l10n = AppLocalizations.of(context);
        // A screen reader (and the keyboard) can step the value up and down.
        return Semantics(
          slider: true,
          label: l10n.addSymptomSeverityLabel,
          value: '${l10n.addSymptomLevel(_severity)}, ${_severityName(l10n)}',
          increasedValue: _severity < 5
              ? l10n.addSymptomLevel(_severity + 1)
              : null,
          decreasedValue: _severity > 1
              ? l10n.addSymptomLevel(_severity - 1)
              : null,
          onIncrease: _severity < 5 ? () => setState(() => _severity++) : null,
          onDecrease: _severity > 1 ? () => setState(() => _severity--) : null,
          child: GestureDetector(
            key: const Key('add-symptom-slider'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              _handleSliderTouch(details.localPosition.dx, width);
            },
            onHorizontalDragUpdate: (details) {
              _handleSliderTouch(details.localPosition.dx, width);
            },
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Track
                  Positioned(
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.cardFill,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),

                  // Fill
                  Positioned(
                    left: 0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: thumbCenter,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.formAccent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),

                  // Discrete step dots
                  Positioned(
                    left: 4,
                    right: 4,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        _StepDot(),
                        _StepDot(),
                        _StepDot(),
                        _StepDot(),
                        _StepDot(),
                      ],
                    ),
                  ),

                  // Thumb
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 150),
                    left: thumbCenter - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: AppColors.headerDark,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // STATUS PILL — "Moderate" label tag
  // ============================================================

  Widget _buildSeverityStatusPill() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.cardFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_severityIcon, size: 18, color: AppColors.textTeal),

            const SizedBox(width: 8),

            // Flexible: a long name (large text, other languages) wraps instead
            // of running out of the pill.
            Flexible(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  );
                },
                child: Text(
                  _severityName(AppLocalizations.of(context)),
                  key: ValueKey(_severityName(AppLocalizations.of(context))),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION 3 — LINKED MEDICATION (card + helper note)
  // ============================================================

  Widget _buildMedicationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(AppLocalizations.of(context).addSymptomMedicationLabel),

        const SizedBox(height: 8),

        _buildMedicationCard(),

        const SizedBox(height: 8),

        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: AppColors.textTeal,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                AppLocalizations.of(context).addSymptomMedicationHelp,
                style: const TextStyle(color: AppColors.textTeal, fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMedicationCard() {
    final l10n = AppLocalizations.of(context);
    final med = _selectedMedication;

    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('add-symptom-medication'),
        borderRadius: BorderRadius.circular(12),
        onTap: _openMedicationPicker,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Thumbnail pill image
              Container(
                width: 40,
                height: 40,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: AppColors.cardFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medication_rounded,
                  size: 20,
                  color: AppColors.textTeal,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            med == null
                                ? l10n.symptomNoMedication
                                : '${med.name} ${med.strength ?? ''}'.trim(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.textTeal,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Text(
                      med == null
                          ? l10n.symptomSelectMedication
                          : (med.form ?? ''),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textTeal,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.cardFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textTeal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MEDICATION PICKER (modal sheet)
  // ============================================================

  void _openMedicationPicker() {
    final l10n = AppLocalizations.of(context);
    final medicines = _medications;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                  child: Text(
                    l10n.symptomSelectMedication,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                // "No medication": the symptom is not linked to anything.
                ListTile(
                  leading: const Icon(
                    Icons.link_off_rounded,
                    color: AppColors.textTeal,
                  ),
                  title: Text(
                    l10n.symptomNoMedication,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: _selectedMedication == null
                      ? const Icon(
                          Icons.check_circle_rounded,
                          size: 22,
                          color: AppColors.formAccent,
                        )
                      : null,
                  onTap: () {
                    setState(() => _selectedMedication = null);
                    Navigator.of(sheetContext).pop();
                  },
                ),

                if (medicines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _medsFailed
                              ? l10n.addSymptomMedsLoadFailed
                              : l10n.symptomNoMedicationsFound,
                          key: const Key('add-symptom-meds-empty'),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        if (_medsFailed)
                          TextButton(
                            key: const Key('add-symptom-meds-retry'),
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              _loadMedications();
                            },
                            child: Text(l10n.appErrorRetry),
                          ),
                      ],
                    ),
                  ),

                for (final medicine in medicines)
                  ListTile(
                    leading: const Icon(
                      Icons.medication_rounded,
                      color: AppColors.textTeal,
                    ),
                    title: Text(
                      '${medicine.name} ${medicine.strength ?? ''}'.trim(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: (medicine.form ?? '').isEmpty
                        ? null
                        : Text(
                            medicine.form!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                    trailing: medicine.id == _selectedMedication?.id
                        ? const Icon(
                            Icons.check_circle_rounded,
                            size: 22,
                            color: AppColors.formAccent,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedMedication = medicine);
                      Navigator.of(sheetContext).pop();
                    },
                  ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // SECTION 4 — NOTES (textarea + char counter)
  // ============================================================

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(AppLocalizations.of(context).addSymptomNotesLabel),

        const SizedBox(height: 8),

        Container(
          constraints: const BoxConstraints(minHeight: 88),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            key: const Key('add-symptom-notes'),
            controller: _notesController,
            maxLines: null,
            minLines: 4,
            maxLength: 250,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).addSymptomNotesHint,
              hintStyle: const TextStyle(
                color: AppColors.fieldHint,
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
              counterText: '',
              isDense: true,
            ),
            onChanged: (value) {
              setState(() => _notesLength = value.length);
            },
          ),
        ),

        const SizedBox(height: 6),

        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$_notesLength/250',
            style: const TextStyle(
              color: AppColors.textTeal,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SECTION 5/6 — SAVE BUTTON + CANCEL
  // ============================================================

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          enabled: !_saving,
          child: InkWell(
            key: const Key('add-symptom-save'),
            borderRadius: BorderRadius.circular(12),
            onTap: _saving ? null : _saveSymptom,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.formAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_saving)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    )
                  else
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: AppColors.surface,
                    ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context).addSymptomSave,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 6),

        Center(
          child: InkWell(
            key: const Key('add-symptom-cancel'),
            onTap: () {
              Navigator.of(context).maybePop();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                AppLocalizations.of(context).cancel,
                style: const TextStyle(
                  color: AppColors.textTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SMALL HELPERS
// ============================================================

/// Mild/Severe extreme marker dot.
class _SeverityDot extends StatelessWidget {
  const _SeverityDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// A small step dot on the slider track.
class _StepDot extends StatelessWidget {
  const _StepDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
    );
  }
}
