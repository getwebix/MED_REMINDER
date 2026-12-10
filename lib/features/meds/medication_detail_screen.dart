import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/dose_time.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../models/medication.dart';
import '../../models/schedule.dart';
import '../../repositories/medication_repository.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'edit_medication_screen.dart';
import 'allergy_match.dart';
import 'interaction_checker.dart';
import 'inventory_data.dart';
import 'inventory_source.dart';
import 'med_card_info.dart';
import 'medicine_safety_check.dart';
import 'meds_source.dart';
import 'schedule_label.dart';
import '../../core/profile/profile_access.dart';

/// The live document of one medicine (null when it does not exist).
typedef MedicationWatcher = Stream<Medication?> Function(
  String profileId,
  String medicationId,
);

/// The details of one medicine: what it is, when it is taken, the next dose,
/// and a safety section worked out on the phone from facts: an allergy on file,
/// a known interaction with another medicine of the profile, low stock.
///
/// The actions are Edit and Discontinue (the same dialog and the same archive
/// reason as the Meds list). The document is live: an edit shows at once.
class MedicationDetailScreen extends StatefulWidget {
  const MedicationDetailScreen({
    super.key,
    required this.profileId,
    required this.medicationId,
    this.watchMedication,
    this.allergenNames,
    this.activeMedicineNames,
    this.medsSource,
    this.inventorySource,
    this.clock,
  });

  final String profileId;
  final String medicationId;

  /// Where the zone, the archive and the stock come from (null = Firebase).
  /// The Meds list passes its own, so both screens read the same source.
  /// The rest are test seams.
  @visibleForTesting
  final MedicationWatcher? watchMedication;
  @visibleForTesting
  final AllergenNames? allergenNames;
  @visibleForTesting
  final ActiveMedicineNames? activeMedicineNames;
  final MedsSource? medsSource;
  final InventorySource? inventorySource;
  @visibleForTesting
  final DateTime Function()? clock;

  @override
  State<MedicationDetailScreen> createState() => _MedicationDetailScreenState();
}

/// What the safety check found for one medicine.
class _Safety {
  const _Safety({
    this.allergens = const [],
    this.interacting = const [],
    this.failed = false,
  });

  /// The allergies on file that this medicine matches by name.
  final List<String> allergens;
  final List<String> interacting;

  /// The allergies or the other medicines could not be read: the section then
  /// says so instead of claiming there is nothing.
  final bool failed;
}

class _MedicationDetailScreenState extends State<MedicationDetailScreen> {
  late final MedsSource _meds = widget.medsSource ?? FirebaseMedsSource();
  late final InventorySource _inventory =
      widget.inventorySource ?? FirebaseInventorySource();

  late Stream<Medication?> _stream;
  StreamSubscription<List<InventoryItem>>? _stockSubscription;
  List<InventoryItem> _stock = const [];
  tz.Location? _zone;

  Future<_Safety>? _safety;
  String? _safetyName;

  bool _isArchiving = false;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _stream = _open();
    _loadZone();
    _watchStock();
  }

  @override
  void dispose() {
    _stockSubscription?.cancel();
    super.dispose();
  }

  Stream<Medication?> _open() {
    // A failure to even start reading is shown like a failed read (with Try
    // again), not as a crash.
    try {
      final watcher =
          widget.watchMedication ??
          (String profileId, String medicationId) =>
              MedicationRepository.instance.watchMedication(
                profileId: profileId,
                medicationId: medicationId,
              );
      return watcher(widget.profileId, widget.medicationId);
    } catch (e) {
      return Stream<Medication?>.error(e);
    }
  }

  /// The profile's time zone, for the next dose. When it cannot be read the
  /// next-dose line is left out (nothing is guessed).
  Future<void> _loadZone() async {
    try {
      final zone = await _meds.zoneOf(widget.profileId);
      if (mounted) setState(() => _zone = zone);
    } catch (e) {
      debugPrint('Medicine details: could not read the time zone — $e');
    }
  }

  /// The stock, for the low-stock notice. When it cannot be read there is no
  /// notice (stock that is not known is never reported as low).
  void _watchStock() {
    try {
      _stockSubscription = _inventory
          .watch(widget.profileId)
          .listen(
            (items) {
              if (mounted) setState(() => _stock = items);
            },
            onError: (Object e) {
              debugPrint('Medicine details: could not read the stock — $e');
            },
          );
    } catch (e) {
      debugPrint('Medicine details: could not read the stock — $e');
    }
  }

  // ============================================================
  // SAFETY (worked out on the phone)
  // ============================================================

  Future<_Safety> _checkSafety(Medication med) async {
    try {
      final allergies =
          await (widget.allergenNames ?? allergenNamesFromFirestore)(
            widget.profileId,
          );
      final names =
          await (widget.activeMedicineNames ??
              activeMedicineNamesFromFirestore)(widget.profileId);
      // The other medicines: this one is in the list too (once).
      final others = [...names];
      others.remove(med.name);
      return _Safety(
        allergens: AllergyMatcher.matching(allergies, med.name),
        interacting: InteractionChecker.checkInteractions(med.name, others),
      );
    } catch (e) {
      debugPrint('Medicine details: safety check failed — $e');
      return const _Safety(failed: true);
    }
  }

  Future<_Safety> _safetyFor(Medication med) {
    if (_safety == null || _safetyName != med.name) {
      _safetyName = med.name;
      _safety = _checkSafety(med);
    }
    return _safety!;
  }

  void _retrySafety() {
    setState(() {
      _safety = null;
      _safetyName = null;
    });
  }

  // ============================================================
  // DISCONTINUE
  // ============================================================

  Future<void> _discontinue(Medication med) async {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    final l10n = AppLocalizations.of(context);
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.medsDiscontinueTitle(med.name)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.medsDiscontinueBody),
              const SizedBox(height: 16),
              TextField(
                key: const Key('discontinue-reason'),
                controller: reason,
                maxLines: 2,
                maxLength: 200,
                decoration: InputDecoration(
                  labelText: l10n.medsDiscontinueReasonLabel,
                  hintText: l10n.medsDiscontinueReasonHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('discontinue-cancel'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('discontinue-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.medsDiscontinue),
          ),
        ],
      ),
    );
    // Not disposed here: the dialog is still animating out and would read it.
    final text = reason.text.trim();
    if (confirmed != true || !mounted) return;

    setState(() => _isArchiving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final outcome = await queuedWrite(
        () => _meds.archive(
          profileId: widget.profileId,
          medicationId: widget.medicationId,
          reason: text.isEmpty ? Medication.discontinuedByUserCode : text,
        ),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            outcome == SaveOutcome.queued
                ? l10n.savedQueuedNotice
                : l10n.medsMovedToArchived(med.name),
          ),
        ),
      );
      if (mounted) navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppErrorText.of(l10n, e)),
          backgroundColor: AppColors.error,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.medsDiscontinueError),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isArchiving = false);
    }
  }

  void _edit() {
    if (!accessAllows(context, (a) => a.canEditMedications)) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMedicationScreen(
          profileId: widget.profileId,
          medicationId: widget.medicationId,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Medication?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(),
            body: ErrorRetryView(
              error: AppException.fromAny(snapshot.error!),
              retryKey: const Key('med-detail-retry'),
              onRetry: () => setState(() => _stream = _open()),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(),
            body: const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: SkeletonList(count: 3),
            ),
          );
        }

        final medication = snapshot.data;
        if (medication == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(),
            body: _buildNotFound(context),
          );
        }
        return _buildDetails(context, medication);
      },
    );
  }

  Widget _buildDetails(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(med.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          AccessGate(
            allow: (a) => a.canEditMedications,
            child: IconButton(
              key: const Key('med-detail-edit'),
              onPressed: _isArchiving ? null : _edit,
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.medDetEdit,
            ),
          ),
          if (med.isActive)
            AccessGate(
              allow: (a) => a.canEditMedications,
              child: IconButton(
                key: const Key('med-detail-discontinue'),
                onPressed: _isArchiving ? null : () => _discontinue(med),
                icon: _isArchiving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.archive_outlined),
                tooltip: l10n.medsDiscontinue,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatus(context, med),
            const SizedBox(height: 16),
            _buildMedicine(context, med),
            const SizedBox(height: 20),
            _buildSchedule(context, med),
            if (med.isActive) ...[
              const SizedBox(height: 20),
              _buildSafety(context, med),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STATUS
  // ============================================================

  Widget _buildStatus(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    final active = med.isActive;
    final color = active ? AppColors.formAccent : Colors.grey;
    final reason = med.archivedReason;
    return Container(
      key: const Key('med-detail-status'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: active ? 0.08 : 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.check_circle : Icons.archive,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Text(
            active ? l10n.medDetActive : l10n.medDetArchived,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (med.isArchived && reason != null && reason.isNotEmpty) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Medication.isDefaultArchiveReason(reason)
                    ? l10n.medsDiscontinuedByUser
                    : reason,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // MEDICINE
  // ============================================================

  Widget _buildMedicine(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    final dose = med.doseAmount == null
        ? null
        : '${med.doseAmount} ${med.doseUnit ?? ''}'.trim();
    final instructions = med.instructions;
    return _SectionCard(
      title: l10n.medDetSecMedicine,
      icon: Icons.medication_rounded,
      children: [
        _InfoRow(l10n.medDetName, med.name),
        if (med.strength != null && med.strength!.isNotEmpty)
          _InfoRow(l10n.medDetStrength, med.strength!),
        if (med.form != null && med.form!.isNotEmpty)
          _InfoRow(l10n.medDetForm, med.form!),
        if (dose != null) _InfoRow(l10n.medDetDose, dose),
        if (instructions != null && instructions.isNotEmpty)
          _InfoRow(l10n.medDetInstructions, instructions),
        _InfoRow(l10n.medDetSource, _sourceText(l10n, med.source)),
      ],
    );
  }

  static String _sourceText(AppLocalizations l10n, MedicationSource source) {
    return switch (source) {
      MedicationSource.search => l10n.medFormSourceSearch,
      MedicationSource.scan => l10n.medFormSourceScan,
      MedicationSource.manual => l10n.addMedManualEntry,
    };
  }

  // ============================================================
  // SCHEDULE
  // ============================================================

  Widget _buildSchedule(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    final s = med.schedule;
    final summary = ScheduleWords.summary(context, l10n, s);
    final next = med.isActive ? _nextDose(context, med) : null;
    return _SectionCard(
      title: l10n.medDetSecSchedule,
      icon: Icons.schedule_rounded,
      children: [
        _InfoRow(l10n.medDetType, ScheduleWords.typeLabel(l10n, s.type)),
        if (summary.isNotEmpty) _InfoRow(l10n.medDetSummary, summary),
        if (next != null)
          _InfoRow(l10n.medDetNextDose, next, valueKey: 'next-dose'),
        if (s.mealRelation != MealRelation.noRelation)
          _InfoRow(
            l10n.medDetMeal,
            ScheduleWords.mealLabel(l10n, s.mealRelation),
          ),
        _InfoRow(l10n.medDetStarts, ScheduleWords.date(context, s.startDate)),
        if (s.endDate != null)
          _InfoRow(l10n.medDetEnds, ScheduleWords.date(context, s.endDate!)),
      ],
    );
  }

  /// The next dose in words: from the schedule, in the profile's zone. Null
  /// when the zone is not known yet (nothing is guessed).
  String? _nextDose(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    if (med.schedule.type == ScheduleType.prn) return l10n.medDetNextPrn;
    final zone = _zone;
    if (zone == null) return null;

    final now = _now;
    final info = MedCardInfo.build(medication: med, zone: zone, now: now);
    final at = info.nextDoseAt;
    final offset = info.localDayOffset(now);
    if (at == null || offset == null) return l10n.medDetNextNone;

    final time = formatDoseTime(context, at);
    if (offset <= 0) return l10n.medDetNextToday(time);
    if (offset == 1) return l10n.medsNextDoseTomorrow(time);
    return l10n.medsNextDoseWeekday(ScheduleWords.weekdayOf(context, at), time);
  }

  // ============================================================
  // SAFETY
  // ============================================================

  Widget _buildSafety(BuildContext context, Medication med) {
    final l10n = AppLocalizations.of(context);
    return _SectionCard(
      title: l10n.medDetSecSafety,
      icon: Icons.health_and_safety_outlined,
      children: [
        FutureBuilder<_Safety>(
          future: _safetyFor(med),
          builder: (context, snapshot) {
            final safety = snapshot.data;
            if (safety == null) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            return _buildSafetyBody(context, med, safety);
          },
        ),
      ],
    );
  }

  Widget _buildSafetyBody(
    BuildContext context,
    Medication med,
    _Safety safety,
  ) {
    final l10n = AppLocalizations.of(context);
    final low = _isLowStock(med);
    final rows = <Widget>[];

    if (safety.failed) {
      rows.add(
        _SafetyRow(
          key: const Key('safety-failed'),
          title: l10n.medDetSafetyFailedTitle,
          message: l10n.medDetSafetyFailedBody,
          color: AppColors.textSecondary,
          icon: Icons.cloud_off_outlined,
          action: TextButton(
            key: const Key('safety-retry'),
            onPressed: _retrySafety,
            child: Text(l10n.appErrorRetry),
          ),
        ),
      );
    } else {
      if (safety.allergens.isNotEmpty) {
        rows.add(
          _SafetyRow(
            key: const Key('safety-allergy'),
            title: l10n.medDetSafetyAllergyTitle,
            message: l10n.medDetSafetyAllergyBody(
              med.name,
              safety.allergens.join(', '),
            ),
            color: AppColors.error,
            icon: Icons.warning_amber_rounded,
          ),
        );
      }
      if (safety.interacting.isNotEmpty) {
        rows.add(
          _SafetyRow(
            key: const Key('safety-interaction'),
            title: l10n.medDetSafetyInteractionTitle,
            message: l10n.medDetSafetyInteractionBody(
              med.name,
              safety.interacting.join(', '),
            ),
            color: AppColors.error,
            icon: Icons.sync_problem_rounded,
          ),
        );
      }
    }

    if (low) {
      rows.add(
        _SafetyRow(
          key: const Key('safety-low-stock'),
          title: l10n.medDetSafetyLowTitle,
          message: l10n.medDetSafetyLowBody,
          color: AppColors.interactionWarningAmber,
          icon: Icons.inventory_2_outlined,
        ),
      );
    }

    if (!safety.failed && rows.isEmpty) {
      rows.add(
        _SafetyRow(
          key: const Key('safety-none'),
          title: l10n.medDetSafetyNone,
          message: null,
          color: AppColors.formAccent,
          icon: Icons.check_circle_outline,
        ),
      );
    }

    rows.add(
      Text(
        l10n.warnDisclaimer,
        key: const Key('safety-disclaimer'),
        style: const TextStyle(
          fontSize: 11,
          height: 1.4,
          color: AppColors.fieldHint,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  /// Low stock from the real count (never from a server flag).
  bool _isLowStock(Medication med) {
    for (final item in _stock) {
      if (item.medicationId == med.id) return item.isLowStock;
    }
    return false;
  }

  // ============================================================
  // NOT FOUND
  // ============================================================

  Widget _buildNotFound(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: AppColors.fieldHint),
            const SizedBox(height: 16),
            Text(
              l10n.medDetNotFoundTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.medDetNotFoundBody,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SMALL WIDGETS
// ============================================================

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.formAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// A label and its value. The label takes a share of the width (not a fixed
/// one) so long words in other languages and large text still fit.
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.valueKey});

  final String label;
  final String value;
  final String? valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              key: valueKey == null ? null : Key('med-detail-$valueKey'),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyRow extends StatelessWidget {
  const _SafetyRow({
    super.key,
    required this.title,
    required this.message,
    required this.color,
    required this.icon,
    this.action,
  });

  final String title;
  final String? message;
  final Color color;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      message!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  ?action,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
