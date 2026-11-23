import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../core/vitals/vital_input.dart';
import '../../core/vitals/vital_models.dart';
import '../../core/vitals/vital_types.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/firebase_vitals_repository.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'add_vitals_entry_data.dart';
import 'add_vitals_entry_parts.dart';
import 'vitals_data.dart';
import 'vitals_words.dart';

/// Loads the newest reading of a kind (the default reads Firestore).
typedef VitalLatestLoader = Future<VitalReading?> Function(
  String memberId,
  VitalKind kind,
);

/// Saves a reading (the default writes to Firestore).
typedef VitalSaver = Future<void> Function(String memberId, VitalReading r);

/// Home → Vitals → "+": log a blood pressure, glucose, weight or heart rate
/// reading for the selected profile.
///
/// Nothing is pre-filled: the person types the value, so a made-up number can
/// never be saved by accident. "Last" shows the real newest reading, if any.
/// The value is checked here and again by the Firestore rules. Saving offline
/// is queued by Firestore: after 3 seconds the screen goes on as saved.
class AddVitalsEntryScreen extends StatefulWidget {
  const AddVitalsEntryScreen({
    super.key,
    required this.userName,
    this.initialType = VitalType.bloodPressure,
    this.profileId,
    this.loadLatest,
    this.save,
  });

  final String userName;
  final VitalType initialType;

  /// The profile to log for (null = the profile the app has selected).
  final String? profileId;

  /// Test seam: loads the newest reading (null = Firestore).
  @visibleForTesting
  final VitalLatestLoader? loadLatest;

  /// Test seam: saves the reading (null = Firestore).
  @visibleForTesting
  final VitalSaver? save;

  @override
  State<AddVitalsEntryScreen> createState() => _AddVitalsEntryScreenState();
}

class _AddVitalsEntryScreenState extends State<AddVitalsEntryScreen> {
  late VitalType _type = widget.initialType;
  late DateTime _time = DateTime.now();

  final _primary = TextEditingController();
  final _secondary = TextEditingController();
  final _pulse = TextEditingController();

  bool _saving = false;

  /// The newest saved reading of the chosen type (null = none / not loaded).
  VitalReading? _previous;

  VitalKind get _kind => VitalsData.kindOf(_type);

  String? get _memberId {
    final given = widget.profileId;
    if (given != null && given.isNotEmpty) return given;
    return ProfileController.instance.memberId;
  }

  @override
  void initState() {
    super.initState();
    _loadPrevious();
  }

  @override
  void dispose() {
    _primary.dispose();
    _secondary.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _loadPrevious() async {
    final memberId = _memberId;
    final kind = _kind;
    if (memberId == null || memberId.isEmpty) return;

    VitalReading? latest;
    try {
      final load =
          widget.loadLatest ??
          (m, k) => FirebaseVitalsRepository.instance.latest(m, k);
      latest = await load(memberId, kind);
    } catch (e) {
      debugPrint('Add vitals: could not load last reading — $e');
    }
    // The person may have chosen another type while this was loading.
    if (!mounted || kind != _kind) return;
    setState(() => _previous = latest);
  }

  String? _lastText(AppLocalizations l10n) {
    final prev = _previous;
    if (prev == null) return null;

    final value = prev.kind == VitalKind.bloodPressure && prev.value2 != null
        ? '${VitalInput.formatNumber(prev.value)}/'
              '${VitalInput.formatNumber(prev.value2!)}'
        : VitalInput.formatNumber(prev.value);
    return l10n.vitalsLast(
      value,
      prev.unit,
      VitalsWords.line(context, prev.measuredAt),
    );
  }

  void _changeType(VitalType type) {
    if (_type == type) return;
    setState(() {
      _type = type;
      _previous = null;
      _primary.clear();
      _secondary.clear();
      _pulse.clear();
    });
    _loadPrevious();
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: now.subtract(const Duration(days: 365 * 2)),
      lastDate: now,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (time == null || !mounted) return;

    setState(() {
      _time = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _saveEntry() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);

    final parsed = VitalInput.parse(
      kind: _kind,
      primaryText: _primary.text,
      secondaryText: _secondary.text,
      pulseText: _pulse.text,
      measuredAt: _time,
    );
    final reading = parsed.reading;
    if (reading == null) {
      _showMessage(_issueMessage(l10n, parsed.issue!));
      return;
    }

    final memberId = _memberId;
    if (memberId == null || memberId.isEmpty) {
      _showMessage(l10n.vitalsErrNoProfile);
      return;
    }

    setState(() => _saving = true);

    try {
      final write =
          widget.save ??
          (m, r) async {
            await FirebaseVitalsRepository.instance.addManual(m, r);
          };
      final outcome = await queuedWrite(() => write(memberId, reading));
      if (!mounted) return;
      if (outcome == SaveOutcome.queued) {
        _showMessage(l10n.savedQueuedNotice);
      }

      Navigator.of(context).pop(
        AddVitalsEntryResult(
          type: _type,
          recordedAt: reading.measuredAt,
          primaryValue: reading.value,
          secondaryValue: reading.value2,
          pulse: reading.pulse?.round(),
        ),
      );
    } on AppException catch (e) {
      debugPrint('Add vitals: save failed (${e.type}) — ${e.message}');
      if (mounted) {
        _showMessage(
          e.type == AppExceptionType.permission
              ? l10n.vitalsSavePermission
              : l10n.vitalsSaveFailed,
        );
      }
    } catch (e) {
      debugPrint('Add vitals: save failed — $e');
      if (mounted) _showMessage(l10n.vitalsSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _issueMessage(AppLocalizations l10n, VitalInputIssue issue) {
    String n(double? v) => v == null ? '' : VitalInput.formatNumber(v);

    switch (issue.problem) {
      case VitalInputProblem.empty:
        return l10n.vitalsErrEmpty;
      case VitalInputProblem.notANumber:
        return l10n.vitalsErrNotNumber;
      case VitalInputProblem.range:
        return l10n.vitalsErrRange(
          n(issue.min),
          n(issue.max),
          AddVitalsEntryData.unitFor(_type),
        );
      case VitalInputProblem.diastolicMissing:
        return l10n.vitalsErrDiastolicMissing;
      case VitalInputProblem.diastolicRange:
        return l10n.vitalsErrDiastolicRange(n(issue.min), n(issue.max));
      case VitalInputProblem.diastolicNotLower:
        return l10n.vitalsErrDiastolicNotLower;
      case VitalInputProblem.pulseRange:
        return l10n.vitalsErrPulseRange(n(issue.min), n(issue.max));
      case VitalInputProblem.timeInFuture:
        return l10n.vitalsErrFuture;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AddVitalsHeader(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VitalTypePicker(selected: _type, onSelected: _changeType),
                      const SizedBox(height: 18),
                      VitalValueSection(
                        type: _type,
                        primary: _primary,
                        secondary: _secondary,
                        lastText: _lastText(l10n),
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      if (_type == VitalType.bloodPressure) ...[
                        VitalPulseCard(controller: _pulse),
                        const SizedBox(height: 16),
                      ],
                      VitalTimeSection(time: _time, onTap: _pickTime),
                      const SizedBox(height: 16),
                      VitalTipCard(type: _type),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 56,
                        child: FilledButton(
                          key: const Key('vitals-save'),
                          onPressed: _saving ? null : _saveEntry,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.formAccent,
                            disabledBackgroundColor: AppColors.formAccent
                                .withValues(alpha: 0.6),
                            foregroundColor: AppColors.surface,
                            elevation: 3,
                            shadowColor: AppColors.formAccent.withValues(
                              alpha: 0.22,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.surface,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.check_rounded, size: 19),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        l10n.vitalsAddSave,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        key: const Key('vitals-cancel'),
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: Text(
                          MaterialLocalizations.of(context).cancelButtonLabel,
                          style: const TextStyle(
                            color: AppColors.formAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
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
    );
  }
}
