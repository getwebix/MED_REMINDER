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

  /// The suggestions are already filtered by DrugRepository. Class-level
  /// matches come first ("Primary Match"), then specific drugs.
  List<_AllergySuggestion> get _visibleSuggestions {
    final classMatches = _suggestions.where((item) => !item.related).toList();
    final drugMatches = _suggestions.where((item) => item.related).toList();
    return [...classMatches, ...drugMatches];
  }

  /// The index of the suggestion that gets the "Primary Match" badge.
  int _primaryIndexFor(List<_AllergySuggestion> items) {
    final query = _nameController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return 0;
    }

    final index = items.indexWhere(
      (item) => item.name.toLowerCase().contains(query),
    );

    return index == -1 ? 0 : index;
  }

  void _selectSuggestion(String name) {
    setState(() {
      _category = AllergyCategory.medication;
      _nameController.text = name;
      _nameController.selection = TextSelection.collapsed(offset: name.length);
    });
  }

  // ============================================================
  // SUGGESTIONS FROM THE DRUG LIST
  // ============================================================
  /// Searches both drug names AND drug classes (e.g., "Penicillins").
  /// Debounced — 300ms wait after user stops typing.
  Future<void> _loadSuggestions(String query) async {
    final trimmed = query.trim().toLowerCase();

    // Cancel any pending debounce timer
    _suggestionDebounce?.cancel();

    if (trimmed.isEmpty) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isLoadingSuggestions = false;
        });
      }
      return;
    }

    // Debounce — wait 300ms after user stops typing
    _suggestionDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() => _isLoadingSuggestions = true);

      try {
        final results = <_AllergySuggestion>[];

        // 1. Search drugs by prefix (matches name + synonyms)
        final drugs = await DrugRepository.instance.searchDrugs(
          trimmed,
          limit: 8,
        );
        for (final drug in drugs) {
          final isIngredientLevel = drug.termType == 'IN';
          String subtitle;

          if (drug.isPakistani) {
            // Pakistani brand → show generic name as subtitle
            final generic = drug.synonyms.isNotEmpty
                ? drug.synonyms.first
                : drug.name;
            subtitle = l10n.addAllergySubBrandGeneric(generic);
          } else if (isIngredientLevel) {
            // Active ingredient → show first class
            subtitle = drug.classIds.isNotEmpty
                ? l10n.addAllergySubIngredientClass(drug.classIds.first)
                : l10n.addAllergySubIngredient;
          } else {
            // Specific drug (SCD) → show strength + dose form
            final parts = <String>[
              if (drug.hasStrength) drug.strength!,
              if (drug.hasDoseForm) drug.doseForm!,
            ];
            subtitle = parts.isNotEmpty
                ? parts.join(' • ')
                : l10n.addAllergySubMedication;
          }

          results.add(
            _AllergySuggestion(
              name: drug.name,
              subtitle: subtitle,
              related: true,
            ),
          );
        }

        // 2. Search by drug class (e.g., "penicil" → "Penicillins")
        final allDrugs = await DrugRepository.instance.getAllDrugs();
        final matchingClasses = <String>{};
        for (final drug in allDrugs) {
          for (final classId in drug.classIds) {
            if (classId.toLowerCase().contains(trimmed)) {
              matchingClasses.add(classId);
            }
          }
        }

        // Add class suggestions (skip if already in results by name)
        for (final className in matchingClasses.take(5)) {
          if (results.any(
            (r) => r.name.toLowerCase() == className.toLowerCase(),
          )) {
            continue;
          }
          results.add(
            _AllergySuggestion(
              name: className,
              subtitle: l10n.addAllergySubClass,
              related: false,
            ),
          );
        }

        if (mounted) {
          setState(() {
            _suggestions = results.take(8).toList();
            _isLoadingSuggestions = false;
          });
        }
      } catch (e) {
        if (mounted) {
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

  /// Saves the allergy for the selected profile.
  Future<void> _save() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage(AppLocalizations.of(context).allergySheetNameRequired);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final profileId = widget.profileId ?? ProfileController.instance.memberId;
      if (profileId == null || profileId.isEmpty) {
        _showMessage(AppLocalizations.of(context).medsNoProfile);
        return;
      }

      final source = widget.source ?? FirebaseAllergiesSource();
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
              ? AppLocalizations.of(context).savedQueuedNotice
              : AppLocalizations.of(context).addAllergySaved(name),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        _showMessage(AppErrorText.of(AppLocalizations.of(context), e));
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
        controller: _nameController,
        onChanged: (value) {
          setState(() {});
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
    final items = _visibleSuggestions;
    final primaryIndex = _primaryIndexFor(items);

    final tiles = <Widget>[];

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final isPrimary = i == primaryIndex;

      if (i > 0) {
        tiles.add(const SizedBox(height: 8));
      }

      tiles.add(_buildSuggestionTile(item, isPrimary: isPrimary));
    }

    return tiles;
  }

  Widget _buildSuggestionTile(
    _AllergySuggestion item, {
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: () {
        _selectSuggestion(item.name);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
              color: isPrimary ? AppColors.formAccent : AppColors.transparent,
              width: 4,
            ),
          ),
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
              child: Icon(
                item.related
                    ? Icons.medication_rounded
                    : Icons.medication_liquid_rounded,
                size: 20,
                color: AppColors.reportPrimary,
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
                          item.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.reportPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      if (isPrimary) ...[
                        const SizedBox(width: 8),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.permissionsBadgeBackground,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            AppLocalizations.of(context).addAllergyPrimaryMatch,
                            style: TextStyle(
                              color: AppColors.reportTargetText,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 2),

                  Text(
                    item.subtitle,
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

            if (isPrimary)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.formAccent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.surface,
                ),
              )
            else
              const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: AppColors.permissionsSecondary,
              ),
          ],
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

    return GestureDetector(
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
              Icon(Icons.warning_amber_rounded, size: 16, color: indicatorColor)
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
        GestureDetector(
          onTap: _save,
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
                Icon(
                  Icons.health_and_safety_rounded,
                  size: 20,
                  color: AppColors.surface,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context).addAllergySave,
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

        const SizedBox(height: 6),

        Center(
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).maybePop();
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                AppLocalizations.of(context).addAllergyCancel,
                style: TextStyle(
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
  const _AllergySuggestion({
    required this.name,
    required this.subtitle,
    this.related = false,
  });

  final String name;
  final String subtitle;
  final bool related;
}
