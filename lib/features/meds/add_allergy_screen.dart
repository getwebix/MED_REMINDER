import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_error_text.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_colors.dart';

import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../core/profile/profile_controller.dart';
import 'allergies_data.dart';
import 'allergies_source.dart';
import 'allergy_labels.dart';
import 'interaction_checker.dart';

import 'dart:async';

import '../../repositories/drug_repository.dart';

/// Add Allergy: a full screen to record a new allergy of the selected
/// profile: the allergen name (with suggestions from the drug list), an
/// optional note about the reaction (250 characters) and its severity.
class AddAllergyScreen extends StatefulWidget {
  const AddAllergyScreen({super.key, this.source, this.profileId});

  /// Where the allergy is saved (null = Firestore).
  final AllergiesSource? source;

  /// The profile it is saved for (null = the selected profile).
  final String? profileId;

  @override
  State<AddAllergyScreen> createState() => _AddAllergyScreenState();
}

class _AddAllergyScreenState extends State<AddAllergyScreen> {
  // Suggestions come from the drug list (DrugRepository).
  List<_AllergySuggestion> _suggestions = [];
  Timer? _suggestionDebounce;
  bool _isLoadingSuggestions = false;

  /// Only the newest search may show its results (a slow older one must not
  /// replace them).
  int _suggestionRequest = 0;

  /// The name was left empty when the person tried to save.
  bool _nameMissing = false;

  late final TextEditingController _nameController;
  late final TextEditingController _notesController;

  // High is selected until the person chooses another.
  AllergySeverity _severity = AllergySeverity.high;

  AllergyCategory _category = AllergyCategory.medication;

  int _notesLength = 0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _suggestionDebounce?.cancel();
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ============================================================
  // AUTOCOMPLETE HELPERS
  // ============================================================

  void _selectSuggestion(String name) {
    setState(() {
      _category = AllergyCategory.medication;
      _nameMissing = false;
      _nameController.text = name;
      _nameController.selection = TextSelection.collapsed(offset: name.length);
      _suggestions = [];
    });
  }

  // ============================================================
  // SUGGESTIONS FROM THE DRUG LIST
  // ============================================================

  /// Medicine names and ingredients that start like [query] (the bundled drug
  /// list). Debounced: 300 ms after the person stops typing. Class names are
  /// not offered: a medicine is checked against an allergy by NAME, so a class
  /// would look covered when it is not.
  Future<void> _loadSuggestions(String query) async {
    final trimmed = query.trim().toLowerCase();

    _suggestionDebounce?.cancel();
    final request = ++_suggestionRequest;

    if (trimmed.isEmpty) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isLoadingSuggestions = false;
        });
      }
      return;
    }

    _suggestionDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() => _isLoadingSuggestions = true);

      try {
        final drugs = await DrugRepository.instance.searchDrugs(
          trimmed,
          limit: 8,
        );
        final results = <_AllergySuggestion>[];
        for (final drug in drugs) {
          final String subtitle;
          if (drug.isPakistani) {
            // A brand: show the generic name.
            final generic = drug.synonyms.isNotEmpty
                ? drug.synonyms.first
                : drug.name;
            subtitle = l10n.addAllergySubBrandGeneric(generic);
          } else if (drug.termType == 'IN') {
            subtitle = l10n.addAllergySubIngredient;
          } else {
            // A specific drug: strength and form.
            final parts = <String>[
              if (drug.hasStrength) drug.strength!,
              if (drug.hasDoseForm) drug.doseForm!,
            ];
            subtitle = parts.isNotEmpty
                ? parts.join(' • ')
                : l10n.addAllergySubMedication;
          }
          results.add(_AllergySuggestion(name: drug.name, subtitle: subtitle));
        }

        if (mounted && request == _suggestionRequest) {
          setState(() {
            _suggestions = results;
            _isLoadingSuggestions = false;
          });
        }
      } catch (e) {
        debugPrint('Allergy suggestions failed: $e');
        if (mounted && request == _suggestionRequest) {
          setState(() {
            _isLoadingSuggestions = false;
            _suggestions = [];
          });
        }
      }
    });
  }

  // ============================================================
  // BOTTOM NAVIGATION — shared shell pattern
  // ============================================================

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // SAVE
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// The same allergen by name (case, spaces, strength and form ignored).
  static bool _sameAllergen(String a, String b) {
    final x = InteractionChecker.baseName(a);
    final y = InteractionChecker.baseName(b);
    if (x.isNotEmpty && y.isNotEmpty) return x == y;
    return a.trim().toLowerCase() == b.trim().toLowerCase();
  }

  /// The allergies now on file, to avoid adding the same one twice. When they
  /// cannot be read in time the person is not blocked: the allergy is saved.
  Future<List<AllergyRecord>> _existing(
    AllergiesSource source,
    String profileId,
  ) async {
    try {
      return await source
          .watch(profileId)
          .first
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      return const [];
    }
  }

  /// Saves the allergy for the selected profile.
  Future<void> _save() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final profileId = widget.profileId ?? ProfileController.instance.memberId;
      if (profileId == null || profileId.isEmpty) {
        _showMessage(l10n.medsNoProfile);
        return;
      }

      final source = widget.source ?? FirebaseAllergiesSource();

      final existing = await _existing(source, profileId);
      if (existing.any((a) => _sameAllergen(a.name, name))) {
        if (mounted) _showMessage(l10n.addAllergyDuplicate(name));
        return;
      }

      final outcome = await queuedWrite(
        () => source.save(
          profileId: profileId,
          name: name,
          category: _category,
          severity: _severity,
          symptoms: _notesController.text.trim(),
        ),
      );

      if (mounted) {
        _showMessage(
          outcome == SaveOutcome.queued
              ? l10n.savedQueuedNotice
              : l10n.addAllergySaved(name),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        _showMessage(AppErrorText.of(l10n, e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      color: AppColors.permissionsHeader,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
          child: Row(
            children: [
              IconButton(
                key: const Key('add-allergy-back'),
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
                  AppLocalizations.of(context).addAllergyTitle,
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIntroRow(),

          const SizedBox(height: 16),

          _buildAllergenSection(),

          const SizedBox(height: 16),

          _buildReactionSection(),

          const SizedBox(height: 16),

          _buildSeveritySection(),

          const SizedBox(height: 16),

          _buildTypeSection(),

          const SizedBox(height: 16),

          _buildGuardBanner(),

          const SizedBox(height: 20),

          _buildActionStack(),
        ],
      ),
    );
  }

  // ============================================================
  // INTRO ROW — critical pill + step
  // ============================================================

  Widget _buildIntroRow() {
    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.permissionsInactiveFill,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.permissionsErrorIcon,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 6),

                Flexible(
                  child: Text(
                    AppLocalizations.of(context).addAllergyCritical
                        .toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.permissionsHeader,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SECTION 1 — ALLERGEN NAME
  // ============================================================

  Widget _buildAllergenSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).allergySheetNameLabel
                    .toUpperCase(),
                style: TextStyle(
                  color: AppColors.permissionsHeader,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),

            Text(
              '${AppLocalizations.of(context).addAllergyRequired} *',
              style: const TextStyle(
                color: AppColors.permissionsErrorIcon,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        _buildNameField(),

        if (_nameMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              AppLocalizations.of(context).allergySheetNameRequired,
              key: const Key('add-allergy-name-error'),
              style: const TextStyle(
                color: AppColors.permissionsErrorIcon,
                fontSize: 12,
              ),
            ),
          ),

        const SizedBox(height: 10),

        ..._buildSuggestionTiles(),
      ],
    );
  }

  Widget _buildNameField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: AppColors.reportConfigShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        key: const Key('add-allergy-name'),
        controller: _nameController,
        onChanged: (value) {
          setState(() => _nameMissing = false);
          _loadSuggestions(value);
        },
        style: const TextStyle(
          color: AppColors.reportPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        inputFormatters: [LengthLimitingTextInputFormatter(100)],
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).addAllergySearchHint,
          hintStyle: const TextStyle(
            color: AppColors.fieldHint,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          suffixIcon: const Icon(
            Icons.search_rounded,
            size: 22,
            color: AppColors.permissionsSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 16,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  List<Widget> _buildSuggestionTiles() {
    if (_isLoadingSuggestions) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ];
    }

    final tiles = <Widget>[];
    for (var i = 0; i < _suggestions.length; i++) {
      if (i > 0) tiles.add(const SizedBox(height: 8));
      tiles.add(_buildSuggestionTile(_suggestions[i], i));
    }
    return tiles;
  }

  Widget _buildSuggestionTile(_AllergySuggestion item, int index) {
    return Semantics(
      button: true,
      child: InkWell(
        key: Key('allergy-suggestion-$index'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _selectSuggestion(item.name),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: AppColors.permissionsCardShadow,
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.medication_rounded,
                  size: 20,
                  color: AppColors.reportPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.reportPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.permissionsSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: AppColors.permissionsSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION 2 — REACTION DETAILS
  // ============================================================

  Widget _buildReactionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).addAllergyReactionLabel
                    .toUpperCase(),
                style: TextStyle(
                  color: AppColors.permissionsHeader,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),

            Text(
              AppLocalizations.of(context).addAllergyOptional,
              style: TextStyle(
                color: AppColors.permissionsSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Container(
          constraints: const BoxConstraints(minHeight: 96),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: AppColors.reportConfigShadow,
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Column(
            children: [
              TextField(
                key: const Key('add-allergy-notes'),
                controller: _notesController,
                maxLines: null,
                minLines: 3,
                maxLength: 250,
                onChanged: (value) {
                  setState(() => _notesLength = value.length);
                },
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).addAllergyReactionHint,
                  hintStyle: const TextStyle(
                    color: AppColors.fieldHint,
                    fontSize: 14,
                  ),
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  counterText: '',
                  isDense: true,
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$_notesLength / 250',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SECTION 3 — SEVERITY LEVEL
  // ============================================================

  Widget _buildSeveritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).addAllergySeverityLabel.toUpperCase(),
          style: TextStyle(
            color: AppColors.permissionsHeader,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            for (final severity in const [
              AllergySeverity.high,
              AllergySeverity.moderate,
              AllergySeverity.mild,
            ]) ...[
              if (severity != AllergySeverity.high) const SizedBox(width: 8),
              Expanded(
                child: _buildSeverityChip(
                  severity,
                  AllergyLabels.severity(
                    AppLocalizations.of(context),
                    severity,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ============================================================
  // SECTION 4 - TYPE OF ALLERGEN
  // ============================================================

  Widget _buildTypeSection() {
    final l10n = AppLocalizations.of(context);
    final labels = {
      AllergyCategory.medication: l10n.allergyCategoryMedication,
      AllergyCategory.food: l10n.allergyCategoryFood,
      AllergyCategory.environmental: l10n.allergyCategoryEnvironmental,
      AllergyCategory.other: l10n.allergyCategoryOther,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.addAllergyTypeLabel.toUpperCase(),
          style: const TextStyle(
            color: AppColors.permissionsHeader,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in AllergyCategory.values)
              ChoiceChip(
                key: Key('allergy-type-${category.name}'),
                label: Text(labels[category]!),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
                selectedColor: AppColors.formAccent,
                backgroundColor: AppColors.surface,
                labelStyle: TextStyle(
                  color: _category == category
                      ? AppColors.surface
                      : AppColors.permissionsSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                showCheckmark: false,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSeverityChip(AllergySeverity severity, String label) {
    final selected = _severity == severity;

    // Unselected indicator severity color (display only).
    final indicatorColor = selected
        ? AppColors.surface
        : _severityIndicatorColor(severity);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key('add-allergy-severity-${severity.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _severity = severity);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 44,
          decoration: BoxDecoration(
            color: selected ? AppColors.formAccent : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? null
                : const [
                    BoxShadow(
                      color: AppColors.reportConfigShadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (severity == AllergySeverity.high)
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: indicatorColor,
                )
              else
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                  ),
                ),

              const SizedBox(width: 6),

              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? AppColors.surface
                        : AppColors.permissionsSecondary,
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

  Color _severityIndicatorColor(AllergySeverity severity) {
    switch (severity) {
      case AllergySeverity.high:
        return AppColors.permissionsErrorIcon;
      case AllergySeverity.moderate:
        return AppColors.interactionWarningAmber;
      case AllergySeverity.mild:
        return AppColors.symptomMildDot;
    }
  }

  // ============================================================
  // GUARD BANNER
  // ============================================================

  Widget _buildGuardBanner() {
    final typedName = _nameController.text.trim();
    final l10n = AppLocalizations.of(context);
    final allergen = typedName.isEmpty
        ? l10n.addAllergyThisAllergen
        : typedName;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.permissionsSecondary, width: 4),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.reportConfigShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.reportVitalsTile,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              size: 18,
              color: AppColors.permissionsGreenDark,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.addAllergyGuardTitle,
                  style: TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  l10n.addAllergyGuardBody(allergen),
                  style: const TextStyle(
                    color: AppColors.permissionsSecondary,
                    fontSize: 12,
                    height: 1.35,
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
  // ACTION STACK — save + cancel
  // ============================================================

  Widget _buildActionStack() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          enabled: !_isLoading,
          child: InkWell(
            key: const Key('add-allergy-save'),
            borderRadius: BorderRadius.circular(16),
            onTap: _isLoading ? null : _save,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.formAccent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shareButtonShadow,
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isLoading)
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
                      Icons.health_and_safety_rounded,
                      size: 20,
                      color: AppColors.surface,
                    ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context).addAllergySave,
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
            key: const Key('add-allergy-cancel'),
            onTap: () {
              Navigator.of(context).maybePop();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                AppLocalizations.of(context).addAllergyCancel,
                style: const TextStyle(
                  color: AppColors.permissionsSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One autocomplete suggestion.
class _AllergySuggestion {
  const _AllergySuggestion({required this.name, required this.subtitle});

  final String name;
  final String subtitle;
}
