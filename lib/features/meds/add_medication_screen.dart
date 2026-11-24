import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../models/drug.dart';
import '../../models/medication_scan_result.dart';
import '../../repositories/drug_repository.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'add_medication_manual_screen.dart';
import 'interaction_checker.dart';
import 'interaction_warning_data.dart';
import 'interaction_warning_screen.dart';
import 'scan_label_screen.dart';

/// Searches the medicine catalog (the default reads the bundled catalog).
typedef DrugSearch = Future<List<Drug>> Function(String query);

/// The names of the medicines a profile takes now, for the duplicate and
/// interaction check (the default reads Firestore). Throws when they cannot be
/// read.
typedef ActiveMedicineNames = Future<List<String>> Function(String profileId);

Future<List<String>> _activeMedicineNamesFromFirestore(String profileId) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('profiles')
      .doc(profileId)
      .collection('medications')
      .get();
  return [
    for (final doc in snapshot.docs)
      if (doc.data()['status'] != 'archived')
        if (((doc.data()['name'] as String?) ?? '').isNotEmpty)
          doc.data()['name'] as String,
  ];
}

/// What the person chose when the other medicines could not be read.
enum _CheckChoice { retry, skip }

/// Add Medication: the first step of adding a medicine. Search the catalog,
/// scan a label, or type it in by hand.
///
/// Choosing a search result first checks the medicines the profile takes now
/// for a duplicate and for known interactions and shows a warning screen when
/// one is found. If those medicines cannot be read the check cannot run: the
/// person is told, and chooses between trying again and going on without it
/// (it is never skipped silently). Medicines that were discontinued are not
/// part of the check.
class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({
    super.key,
    required this.profileId,
    this.searchDrugs,
    this.activeMedicineNames,
  });

  final String profileId;

  /// Test seam: the medicine search (null = the bundled catalog).
  @visibleForTesting
  final DrugSearch? searchDrugs;

  /// Test seam: the medicines the profile takes now (null = Firestore).
  @visibleForTesting
  final ActiveMedicineNames? activeMedicineNames;

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  List<Drug> _results = [];
  bool _hasSearched = false;
  bool _isSearching = false;
  bool _searchFailed = false;

  /// Counts searches; only the newest one may show its answer, so a slow old
  /// search never overwrites the result of what was typed after it.
  int _searchToken = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ================= SEARCH =================

  Future<void> _onSearchChanged(String query) async {
    final trimmed = query.trim();
    final token = ++_searchToken;

    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _hasSearched = false;
        _isSearching = false;
        _searchFailed = false;
      });
      return;
    }

    setState(() {
      _hasSearched = true;
      _isSearching = true;
      _searchFailed = false;
    });

    try {
      final search = widget.searchDrugs ?? DrugRepository.instance.searchDrugs;
      final results = await search(trimmed);
      if (!mounted || token != _searchToken) return;
      setState(() {
        _results = results;
        _isSearching = false;
      });
    } catch (e) {
      debugPrint('Add medication: search failed — $e');
      if (!mounted || token != _searchToken) return;
      setState(() {
        _results = [];
        _isSearching = false;
        _searchFailed = true;
      });
    }
  }

  /// The Search button: searches what is typed, or puts the cursor in the field.
  void _onSearchButton() {
    if (_searchController.text.trim().isEmpty) {
      _searchFocus.requestFocus();
      return;
    }
    _onSearchChanged(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  // ================= ACTIONS =================

  /// Reads the medicines the profile takes now. When that fails, asks whether
  /// to try again or go on without the check; null = the person cancelled.
  Future<List<String>?> _namesForCheck() async {
    final read =
        widget.activeMedicineNames ?? _activeMedicineNamesFromFirestore;
    while (true) {
      try {
        return await read(widget.profileId);
      } catch (e) {
        debugPrint('Add medication: could not read medicines — $e');
        if (!mounted) return null;
        final choice = await showDialog<_CheckChoice>(
          context: context,
          builder: (dialogContext) {
            final l10n = AppLocalizations.of(dialogContext);
            return AlertDialog(
              key: const Key('add-med-check-failed'),
              title: Text(l10n.addMedCheckFailedTitle),
              content: Text(l10n.addMedCheckFailedBody),
              actions: [
                TextButton(
                  key: const Key('add-med-check-cancel'),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  key: const Key('add-med-check-skip'),
                  onPressed: () =>
                      Navigator.pop(dialogContext, _CheckChoice.skip),
                  child: Text(l10n.addMedCheckSkip),
                ),
                TextButton(
                  key: const Key('add-med-check-retry'),
                  onPressed: () =>
                      Navigator.pop(dialogContext, _CheckChoice.retry),
                  child: Text(l10n.appErrorRetry),
                ),
              ],
            );
          },
        );
        if (choice == _CheckChoice.retry) continue;
        if (choice == _CheckChoice.skip) return const [];
        return null;
      }
    }
  }

  /// Shows a warning; true when the person went on anyway.
  Future<bool> _confirmWarning(InteractionWarningData data) async {
    final action = await Navigator.of(context).push<InteractionWarningAction>(
      MaterialPageRoute(builder: (_) => InteractionWarningScreen(data: data)),
    );
    return action == InteractionWarningAction.proceed;
  }

  Future<void> _selectMedicine(Drug drug) async {
    final existing = await _namesForCheck();
    if (existing == null || !mounted) return;

    if (InteractionChecker.checkDuplicate(drug.name, existing)) {
      final proceed = await _confirmWarning(
        InteractionWarningData.duplicateWarning,
      );
      if (!proceed || !mounted) return;
    }

    final interactions = InteractionChecker.checkInteractions(
      drug.name,
      existing,
    );
    final warning = interactions.isEmpty
        ? null
        : InteractionChecker.buildWarningData(drug.name, interactions);
    if (warning != null) {
      final proceed = await _confirmWarning(warning);
      if (!proceed || !mounted) return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicationManualScreen(
          profileId: widget.profileId,
          preselectedDrug: drug,
        ),
      ),
    );
  }

  Future<void> _scanLabel() async {
    final result = await Navigator.of(context).push<MedicationScanResult>(
      MaterialPageRoute(builder: (_) => const ScanLabelScreen()),
    );
    if (!mounted || result == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicationManualScreen(
          profileId: widget.profileId,
          scanResult: result,
        ),
      ),
    );
  }

  void _addManually() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMedicationManualScreen(profileId: widget.profileId),
      ),
    );
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    // Dark header: light status bar icons.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: _buildBody(),
              ),
            ),
          ),
        ],
      ),
      // Add Medication belongs to the Meds section.
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
          child: ConstrainedBox(
            // At least the whole available height, so the empty state can sit
            // in the middle.
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  _buildActionButtons(),
                  const SizedBox(height: 20),
                  if (_hasSearched) ...[
                    if (!_searchFailed && !_isSearching) ...[
                      _buildResultsHeader(),
                      const SizedBox(height: 14),
                    ],
                    if (_isSearching)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 38),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_searchFailed)
                      _buildSearchFailed(l10n)
                    else if (_results.isEmpty)
                      _buildNoResults()
                    else
                      for (final result in _results)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ResultCard(
                            result: result,
                            onSelect: () => _selectMedicine(result),
                          ),
                        ),
                    if (!_isSearching &&
                        !_searchFailed &&
                        _results.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _buildTipCard(),
                      const SizedBox(height: 24),
                      _buildManualLink(),
                    ],
                  ] else
                    Expanded(child: Center(child: _buildInitialState())),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 70,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.surface,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.addMedTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 8),
                  child: AppAvatar(
                    size: 38,
                    ringColor: AppColors.surface,
                    ringWidth: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.formIcon, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 15),
          const Icon(Icons.search_rounded, color: AppColors.formIcon, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const Key('add-med-search'),
              controller: _searchController,
              focusNode: _searchFocus,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _onSearchButton(),
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.medsSearchHint,
                hintStyle: const TextStyle(
                  color: AppColors.searchHint,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              key: const Key('add-med-clear'),
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: _clearSearch,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.fieldHint,
                size: 20,
              ),
            ),
          // Scan the label of a medicine (inside the search box). Icon only:
          // the labelled "Scan Label" button is right below.
          Semantics(
            button: true,
            label: l10n.addMedScanLabel,
            excludeSemantics: true,
            onTap: _scanLabel,
            child: InkWell(
              key: const Key('add-med-scan-inline'),
              onTap: _scanLabel,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 44,
                height: 40,
                margin: const EdgeInsetsDirectional.only(end: 8, start: 4),
                decoration: BoxDecoration(
                  color: AppColors.formAccent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.document_scanner_outlined,
                  color: AppColors.surface,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _TopActionButton(
            key: const Key('add-med-search-button'),
            label: l10n.addMedSearch,
            icon: Icons.search_rounded,
            selected: true,
            onTap: _onSearchButton,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TopActionButton(
            key: const Key('add-med-scan-button'),
            label: l10n.addMedScanLabel,
            icon: Icons.document_scanner_outlined,
            onTap: _scanLabel,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TopActionButton(
            key: const Key('add-med-manual-button'),
            label: l10n.addMedManualEntry,
            icon: Icons.edit_note_rounded,
            onTap: _addManually,
          ),
        ),
      ],
    );
  }

  Widget _buildResultsHeader() {
    final l10n = AppLocalizations.of(context);
    return Text(
      l10n.addMedMatchingCount(_results.length),
      key: const Key('add-med-count'),
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTipCard() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 14, 16),
      decoration: const BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadiusDirectional.only(
          topEnd: Radius.circular(10),
          bottomEnd: Radius.circular(10),
        ),
        border: BorderDirectional(
          start: BorderSide(color: AppColors.formIcon, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.textPrimary,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.addMedTipTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addMedTipBody,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualLink() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.center,
        children: [
          Text(
            '${l10n.addMedCantFind} ',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          ),
          InkWell(
            key: const Key('add-med-manual-link'),
            onTap: _addManually,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1,
                child: Text(
                  l10n.addMedAddManually,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.formAccent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: const BoxDecoration(
            color: AppColors.successBackground,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.search_rounded,
            size: 38,
            color: AppColors.formAccent,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.addMedEmptyTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.addMedEmptySubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formSubtitle,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchFailed(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 52,
            color: AppColors.fieldHint,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.addMedSearchFailed,
            key: const Key('add-med-search-failed'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('add-med-search-retry'),
            onPressed: () => _onSearchChanged(_searchController.text),
            child: Text(l10n.appErrorRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 52,
            color: AppColors.fieldHint,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.addMedNoResultsTitle,
            key: const Key('add-med-no-results'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addMedNoResultsFor(_searchController.text.trim()),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.formSubtitle, fontSize: 13),
          ),
          const SizedBox(height: 22),
          _buildManualLink(),
        ],
      ),
    );
  }
}

/// One of the three ways to add: Search, Scan Label, Manual Entry.
class _TopActionButton extends StatelessWidget {
  const _TopActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.surface : AppColors.formAccent;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? AppColors.formAccent : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
          side: const BorderSide(color: AppColors.formAccent),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(icon, size: 16, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A search result: name, strength and form. The whole card selects it.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onSelect});

  final Drug result;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      if (result.hasStrength) result.strength!,
      if (result.hasDoseForm) result.doseForm!,
    ].join(' · ');

    return Semantics(
      button: true,
      label: details.isEmpty ? result.name : '${result.name}, $details',
      hint: l10n.addMedSelectAction,
      excludeSemantics: true,
      onTap: onSelect,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          key: Key('add-med-result-${result.rxcui}'),
          onTap: onSelect,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.outline),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cardFill,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.medication_outlined,
                    size: 27,
                    color: AppColors.fieldHint,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          details,
                          style: const TextStyle(
                            color: AppColors.formSubtitle,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.formAccent),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.formAccent,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
