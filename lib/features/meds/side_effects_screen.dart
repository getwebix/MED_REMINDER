import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/reports/report_options.dart';
import '../../core/services/access_guard.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import '../reports/report_preview_screen.dart';
import 'add_symptom_screen.dart';
import 'side_effects_data.dart';
import 'side_effects_labels.dart';
import 'side_effects_source.dart';

/// The side effects recorded for one profile, newest first: the list, a way to
/// add one, a details sheet per entry, and Export (the report builder with the
/// side-effects section already chosen).
///
/// The data comes from [SideEffectsSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile selected in the app.
class SideEffectsScreen extends StatefulWidget {
  const SideEffectsScreen({super.key, this.source, this.profileId});

  /// Where the entries come from (null = Firestore).
  final SideEffectsSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  @override
  State<SideEffectsScreen> createState() => _SideEffectsScreenState();
}

class _SideEffectsScreenState extends State<SideEffectsScreen> {
  late final SideEffectsSource _source =
      widget.source ?? FirebaseSideEffectsSource();

  List<SideEffectEntry> _entries = [];

  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  String? get _profileId =>
      widget.profileId ?? ProfileController.instance.memberId;

  Future<void> _loadEntries() async {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) {
      setState(() {
        _loading = false;
        _error = StateError('No profile selected');
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final entries = await _source.load(profileId);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (e) {
      AccessGuard.reportIfDenied(e);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  int get _entriesThisMonthCount => SideEffectsData.countThisMonth(_entries);

  // ============================================================
  // ACTIONS
  // ============================================================

  Future<void> _addSymptom() async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddSymptomScreen()));

    if (saved == true && mounted) {
      _loadEntries();
    }
  }

  /// The details of one entry (read only).
  void _openEntry(SideEffectEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EntryDetails(entry: entry),
    );
  }

  /// Export opens the report builder with the side-effects section chosen.
  void _exportSummary() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ReportPreviewScreen(
          initialOptions: ReportOptions({ReportSection.sideEffects}),
        ),
      ),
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
                child: _buildContent(),
              ),
            ),
          ),
        ],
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
                  AppLocalizations.of(context).sideEffectsTitle,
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
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEntriesRow(),

          const SizedBox(height: 14),

          if (_loading && _entries.isEmpty)
            const SkeletonList(count: 3)
          else if (_error != null)
            ErrorRetryView(error: _error, onRetry: _loadEntries)
          else if (_entries.isEmpty)
            _buildEmptyState()
          else
            ..._entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildSymptomCard(entry),
              ),
            ),

          const SizedBox(height: 4),

          _buildExportCard(),

          const SizedBox(height: 18),

          _buildFooterNotes(),
        ],
      ),
    );
  }

  // ============================================================
  // ENTRIES ROW
  // ============================================================

  Widget _buildEntriesRow() {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.formAccent,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 7),

        Expanded(
          child: Text(
            AppLocalizations.of(context)
                .sideEffectsThisMonth(_entriesThisMonthCount),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Tooltip(
          message: AppLocalizations.of(context).sideEffectsAddTooltip,
          child: GestureDetector(
            onTap: _addSymptom,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              color: AppColors.transparent,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.formAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.formAccent.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.surface,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SYMPTOM CARD
  // ============================================================

  Widget _buildSymptomCard(SideEffectEntry entry) {
    return GestureDetector(
      onTap: () {
        _openEntry(entry);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSeverityIconCircle(entry),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.symptom,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        entry.medicationLabel.isEmpty
                            ? AppLocalizations.of(context).symptomNoMedication
                            : entry.medicationLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    _formatEntryDate(entry.recordedAt),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).sideEffectsSeverityTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                _buildSeverityDots(entry),

                const SizedBox(width: 8),

                Flexible(
                  child: Text(
                    SideEffectLabels.severity(
                      AppLocalizations.of(context),
                      entry,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _severityColor(entry.level),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SEVERITY ICON + DOTS
  // ============================================================

  Widget _buildSeverityIconCircle(SideEffectEntry entry) {
    final isSevere = entry.level == SideEffectSeverityLevel.severe;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSevere
            ? AppColors.symptomSevereFill
            : AppColors.symptomIconFill,
      ),
      child: Icon(
        _severityIcon(entry.level),
        size: 22,
        color: _severityIconColor(entry.level),
      ),
    );
  }

  Widget _buildSeverityDots(SideEffectEntry entry) {
    final color = _severityColor(entry.level);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final isFilled = index < entry.severity;

        return Container(
          width: 9,
          height: 9,
          margin: EdgeInsets.only(left: index == 0 ? 0 : 5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? color : AppColors.symptomDotEmpty,
          ),
        );
      }),
    );
  }

  IconData _severityIcon(SideEffectSeverityLevel level) {
    switch (level) {
      case SideEffectSeverityLevel.mild:
        return Icons.sentiment_neutral_rounded;
      case SideEffectSeverityLevel.moderate:
        return Icons.sentiment_dissatisfied_rounded;
      case SideEffectSeverityLevel.severe:
        return Icons.sentiment_very_dissatisfied_rounded;
    }
  }

  Color _severityIconColor(SideEffectSeverityLevel level) {
    return level == SideEffectSeverityLevel.severe
        ? AppColors.symptomSevere
        : AppColors.textTeal;
  }

  Color _severityColor(SideEffectSeverityLevel level) {
    switch (level) {
      case SideEffectSeverityLevel.severe:
        return AppColors.symptomSevere;
      case SideEffectSeverityLevel.moderate:
      case SideEffectSeverityLevel.mild:
        return AppColors.formAccent;
    }
  }

  // ============================================================
  // EXPORT CARD
  // ============================================================

  Widget _buildExportCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.formAccent,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.formAccent.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.picture_as_pdf_outlined,
              color: AppColors.surface,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).sideEffectsExportTitle,
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  AppLocalizations.of(context).sideEffectsExportBody,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          GestureDetector(
            onTap: _exportSummary,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                AppLocalizations.of(context).sideEffectsExportButton,
                style: TextStyle(
                  color: AppColors.formAccent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER NOTES
  // ============================================================

  Widget _buildFooterNotes() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context).sideEffectsTapHint,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 6),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 12,
              color: AppColors.fieldHint,
            ),

            const SizedBox(width: 4),

            Flexible(
              child: Text(
                AppLocalizations.of(context).symptomPrivacyNote,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.fieldHint,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.sentiment_satisfied_alt_rounded,
            color: AppColors.fieldHint,
            size: 45,
          ),

          const SizedBox(height: 10),

          Text(
            AppLocalizations.of(context).sideEffectsEmpty,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DATE
  // ============================================================

  /// "Today, 9:41 AM", "Yesterday, 9:41 AM", or "Mon, 12 Nov".
  String _formatEntryDate(DateTime date) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(local.year, local.month, local.day);
    final difference = today.difference(entryDay).inDays;

    if (difference == 0) {
      return l10n.sideEffectsToday(DateFormat.jm(locale).format(local));
    }
    if (difference == 1) {
      return l10n.sideEffectsYesterday(DateFormat.jm(locale).format(local));
    }
    return DateFormat.MMMEd(locale).format(local);
  }
}

// ============================================================
// ENTRY DETAILS SHEET
// ============================================================

class _EntryDetails extends StatelessWidget {
  const _EntryDetails({required this.entry});

  final SideEffectEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final when = entry.recordedAt.toLocal();
    final note = entry.note?.trim() ?? '';

    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            key: const Key('side-effect-details'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.symptom,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                SideEffectLabels.severity(l10n, entry),
                style: TextStyle(
                  color: entry.level == SideEffectSeverityLevel.severe
                      ? AppColors.symptomSevere
                      : AppColors.formAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              row(
                l10n.sideEffectsDetailMedicine,
                entry.medicationLabel.isEmpty
                    ? l10n.symptomNoMedication
                    : entry.medicationLabel,
              ),
              row(
                l10n.sideEffectsDetailWhen,
                '${DateFormat.yMMMEd(locale).format(when)}, '
                '${DateFormat.jm(locale).format(when)}',
              ),
              row(
                l10n.sideEffectsDetailNote,
                note.isEmpty ? l10n.sideEffectsDetailNoNote : note,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
