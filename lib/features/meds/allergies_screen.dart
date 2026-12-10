import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../core/services/access_guard.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'add_allergy_screen.dart';
import 'allergies_data.dart';
import 'allergy_labels.dart';
import 'allergies_source.dart';
import '../../core/profile/profile_access.dart';

/// The allergies of one profile: the list, Add, and Edit / Remove on a card.
///
/// The data comes from [AllergiesSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile that is selected in
/// the app. It is never "the first profile of the signed-in user".
class AllergiesScreen extends StatefulWidget {
  const AllergiesScreen({super.key, this.source, this.profileId});

  /// Where the allergies come from and go to (null = Firestore).
  final AllergiesSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  @override
  State<AllergiesScreen> createState() => _AllergiesScreenState();
}

class _AllergiesScreenState extends State<AllergiesScreen> {
  late final AllergiesSource _source =
      widget.source ?? FirebaseAllergiesSource();

  StreamSubscription<List<AllergyRecord>>? _subscription;
  String? _profileId;
  List<AllergyRecord> _records = const [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  /// Starts listening to the profile's allergies. Does not call setState: it is
  /// used from initState and from inside a setState.
  void _subscribe() {
    _subscription?.cancel();
    final id = widget.profileId ?? ProfileController.instance.memberId;
    _profileId = id;
    _error = null;

    if (id == null || id.isEmpty) {
      _loading = false;
      _error = const AppException(
        type: AppExceptionType.unknown,
        message: 'No profile selected',
      );
      return;
    }

    _loading = true;
    _subscription = _source
        .watch(id)
        .listen(
          (records) {
            if (!mounted) return;
            setState(() {
              _records = records;
              _loading = false;
              _error = null;
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            AccessGuard.reportIfDenied(error);
            if (!mounted) return;
            setState(() {
              _loading = false;
              _error = error;
            });
          },
        );
  }

  void _retry() => setState(_subscribe);

  // ============================================================
  // ACTIONS
  // ============================================================

  Future<void> _openSheet({AllergyRecord? record}) async {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) return;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.allergyScrim,
      builder: (sheetContext) {
        return _AllergyFormSheet(
          source: _source,
          profileId: profileId,
          record: record,
        );
      },
    );
  }

  /// Add Allergy: its own full screen.
  Future<void> _addAllergy() async {
    if (!accessAllows(context, (a) => a.canWrite)) return;
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) return;

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddAllergyScreen(source: _source, profileId: profileId),
      ),
    );
  }

  // ============================================================
  // SEVERITY / CATEGORY PRESENTATION
  // ============================================================

  Color _severityColor(AllergySeverity severity) {
    switch (severity) {
      case AllergySeverity.high:
        return AppColors.permissionsErrorIcon;
      case AllergySeverity.moderate:
        return AppColors.allergyModerateDot;
      case AllergySeverity.mild:
        return AppColors.permissionsGreenDark;
    }
  }

  Color _severityPillBackground(AllergySeverity severity) {
    switch (severity) {
      case AllergySeverity.high:
        return AppColors.permissionsErrorContainer.withValues(alpha: 0.40);
      case AllergySeverity.moderate:
        return AppColors.reportVitalsTile.withValues(alpha: 0.40);
      case AllergySeverity.mild:
        return AppColors.permissionsBadgeBackground.withValues(alpha: 0.40);
    }
  }

  IconData _categoryIcon(AllergyCategory category) {
    switch (category) {
      case AllergyCategory.medication:
        return Icons.medication_rounded;
      case AllergyCategory.food:
        return Icons.local_dining_rounded;
      case AllergyCategory.environmental:
        return Icons.grass_rounded;
      case AllergyCategory.other:
        return Icons.warning_amber_rounded;
    }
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
      color: AppColors.permissionsHeader,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
          child: Row(
            children: [
              IconButton(
                key: const Key('allergies-back'),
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
                  AppLocalizations.of(context).medsAllergies,
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const AppAvatar(
                size: 33,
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCountRow(),

          const SizedBox(height: 14),

          _buildSafetyStrip(),

          const SizedBox(height: 14),

          if (_loading)
            const SkeletonList(count: 2)
          else if (_error != null)
            ErrorRetryView(error: _error, onRetry: _retry)
          else if (_records.isEmpty)
            _buildEmptyState()
          else
            Column(
              children: [
                for (final record in _records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAllergyCard(record),
                  ),
              ],
            ),

          const SizedBox(height: 4),

          _buildGuardCard(),

          const SizedBox(height: 16),

          _buildAddButton(),

          const SizedBox(height: 16),

          _buildFooterNotes(),
        ],
      ),
    );
  }

  // ============================================================
  // COUNT ROW
  // ============================================================

  Widget _buildCountRow() {
    final count = _records.length;

    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.permissionsSecondary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            AppLocalizations.of(context).allergiesCount(count),
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SAFETY STRIP
  // ============================================================

  Widget _buildSafetyStrip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.permissionsCardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.permissionsBadgeBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              size: 16,
              color: AppColors.permissionsGreenDark,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              AppLocalizations.of(context).allergiesSafetyNote,
              style: TextStyle(
                color: AppColors.textSecondary,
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
  // ALLERGY CARD
  // ============================================================

  Widget _buildAllergyCard(AllergyRecord record) {
    final severityColor = _severityColor(record.severity);

    return Semantics(
      button: true,
      child: InkWell(
        key: Key('allergy-card-${record.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          _openSheet(record: record);
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: AppColors.permissionsCardShadow,
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIconBox(record, severityColor),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                record.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.reportPrimary,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            _buildSeverityPill(record),
                          ],
                        ),

                        const SizedBox(height: 3),

                        Text(
                          AllergyLabels.summary(
                            AppLocalizations.of(context),
                            record,
                          ),
                          style: TextStyle(
                            color: severityColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).allergiesAdded(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toString(),
                        ).format(record.addedAt),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.permissionsSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconBox(AllergyRecord record, Color severityColor) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _categoryIcon(record.category),
              size: 22,
              color: AppColors.reportPrimary,
            ),
          ),

          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: severityColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityPill(AllergyRecord record) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _severityPillBackground(record.severity),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AllergyLabels.severity(
          AppLocalizations.of(context),
          record.severity,
        ).toUpperCase(),
        style: TextStyle(
          color: _severityColor(record.severity),
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ============================================================
  // GUARD CARD (non-drug allergies)
  // ============================================================

  Widget _buildGuardCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.permissionsChipFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.permissionsSecondary,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).allergiesOtherTitle,
                  style: TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  AppLocalizations.of(context).allergiesOtherBody,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MAIN ADD BUTTON
  // ============================================================

  Widget _buildAddButton() {
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('allergy-add'),
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          _addAllergy();
        },
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.formAccent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shareButtonShadow,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                size: 20,
                color: AppColors.surface,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).allergiesAddNew,
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
    );
  }

  // ============================================================
  // FOOTER NOTES
  // ============================================================

  Widget _buildFooterNotes() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context).allergiesTapHint,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Container(
      height: 160,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_outlined, color: AppColors.fieldHint, size: 44),

          SizedBox(height: 10),

          Text(
            AppLocalizations.of(context).allergiesEmpty,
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
}

/// The Edit sheet of one allergy: change it, or remove it. Both go to the
/// source; the sheet closes only when that worked.
class _AllergyFormSheet extends StatefulWidget {
  const _AllergyFormSheet({
    required this.source,
    required this.profileId,
    this.record,
  });

  final AllergiesSource source;
  final String profileId;
  final AllergyRecord? record;

  @override
  State<_AllergyFormSheet> createState() => _AllergyFormSheetState();
}

class _AllergyFormSheetState extends State<_AllergyFormSheet> {
  bool _busy = false;

  late final TextEditingController _nameController;
  late final TextEditingController _symptomsController;

  late AllergySeverity _severity;
  late AllergyCategory _category;

  bool get _isEditing => widget.record != null;

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    _nameController = TextEditingController(text: record?.name ?? '');
    _symptomsController = TextEditingController(text: record?.symptoms ?? '');

    _severity = record?.severity ?? AllergySeverity.moderate;
    _category = record?.category ?? AllergyCategory.medication;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symptomsController.dispose();

    super.dispose();
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (!accessAllows(context, (a) => a.canWrite)) return;
    if (_busy) return;
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage(AppLocalizations.of(context).allergySheetNameRequired);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final outcome = await queuedWrite(
        () => widget.source.save(
          profileId: widget.profileId,
          id: widget.record?.id,
          name: name,
          category: _category,
          severity: _severity,
          symptoms: _symptomsController.text.trim(),
        ),
      );
      if (outcome == SaveOutcome.queued) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.savedQueuedNotice)));
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(AppErrorText.of(l10n, e));
    }
  }

  Future<void> _remove() async {
    if (!accessAllows(context, (a) => a.isOwner)) return;
    final record = widget.record;
    if (record == null || _busy) return;

    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.allergyRemoveTitle(record.name)),
        content: Text(l10n.allergyRemoveBody),
        actions: [
          TextButton(
            key: const Key('allergy-remove-cancel'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('allergy-remove-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.allergyRemoveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final outcome = await queuedWrite(
        () => widget.source.remove(profileId: widget.profileId, id: record.id),
      );
      if (outcome == SaveOutcome.queued) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.savedQueuedNotice)));
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(AppErrorText.of(l10n, e));
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHandle(),

                const SizedBox(height: 10),

                _buildSheetHeader(),

                const SizedBox(height: 18),

                _fieldLabel(AppLocalizations.of(context).allergySheetNameLabel),

                _buildNameField(),

                const SizedBox(height: 18),

                _fieldLabel(
                  AppLocalizations.of(context).allergySheetSeverityLabel,
                ),

                _buildSeveritySelector(),

                const SizedBox(height: 18),

                _fieldLabel(
                  AppLocalizations.of(context).allergySheetSymptomsLabel,
                ),

                _buildSymptomsField(),

                const SizedBox(height: 22),

                _buildSaveButton(),

                if (_isEditing) ...[
                  const SizedBox(height: 10),
                  _buildRemoveButton(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.shareBorder,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  Widget _buildSheetHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing
                    ? AppLocalizations.of(context).allergySheetEditTitle
                    : AppLocalizations.of(context).allergySheetAddTitle,
                style: const TextStyle(
                  color: AppColors.reportPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                AppLocalizations.of(context).allergySheetNote,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        IconButton(
          key: const Key('allergy-sheet-close'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.reportSurfaceContainer,
            minimumSize: const Size(44, 44),
          ),
          icon: const Icon(
            Icons.close_rounded,
            size: 18,
            color: AppColors.permissionsHeader,
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  /// No "12/100" counter under the fields (the limit is still enforced).
  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  Widget _buildNameField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        key: const Key('allergy-name'),
        controller: _nameController,
        maxLength: 100,
        buildCounter: _noCounter,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).allergySheetNameHint,
          hintStyle: TextStyle(
            color: AppColors.fieldHint,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildSeveritySelector() {
    final severities = AllergySeverity.values;

    return Row(
      children: [
        for (var i = 0; i < severities.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _buildSeverityButton(severities[i])),
        ],
      ],
    );
  }

  Widget _buildSeverityButton(AllergySeverity severity) {
    final selected = _severity == severity;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key('allergy-severity-${severity.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _severity = severity);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.formAccent
                : AppColors.permissionsChipFill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AllergyLabels.severity(AppLocalizations.of(context), severity),
              style: TextStyle(
                color: selected
                    ? AppColors.surface
                    : AppColors.permissionsSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSymptomsField() {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        key: const Key('allergy-symptoms'),
        controller: _symptomsController,
        maxLength: 500,
        buildCounter: _noCounter,
        maxLines: null,
        minLines: 3,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          height: 1.5,
        ),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).allergySheetSymptomsHint,
          hintStyle: TextStyle(color: AppColors.fieldHint, fontSize: 14),
          contentPadding: EdgeInsets.all(14),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Semantics(
      button: true,
      enabled: !_busy,
      child: InkWell(
        key: const Key('allergy-save'),
        borderRadius: BorderRadius.circular(14),
        onTap: _busy ? null : _save,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.formAccent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shareButtonShadow,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: AppColors.surface,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _isEditing
                      ? AppLocalizations.of(context).allergySheetSave
                      : AppLocalizations.of(context).allergySheetSaveNew,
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
    );
  }

  Widget _buildRemoveButton() {
    return Center(
      child: InkWell(
        key: const Key('allergy-remove'),
        onTap: _busy ? null : _remove,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            AppLocalizations.of(context).allergySheetRemove,
            style: TextStyle(
              color: AppColors.permissionsErrorIcon,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
