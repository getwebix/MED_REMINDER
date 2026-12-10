import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/drug.dart';
import '../../repositories/drug_repository.dart';
import 'add_medication_screen.dart' show DrugSearch;

/// A search to pick one medicine from the catalog, used by the details form to
/// change the medicine. Tapping a result closes the screen with that [Drug].
///
/// The search starts 300 ms after typing stops, and only the newest search
/// shows its answer.
class AddMedicationSearchScreen extends StatefulWidget {
  /// Called when a medicine is picked (the screen also closes with it).
  final void Function(Drug)? onDrugSelected;

  const AddMedicationSearchScreen({
    super.key,
    this.onDrugSelected,
    this.searchDrugs,
  });

  /// Test seam: the search (null = the bundled catalog).
  @visibleForTesting
  final DrugSearch? searchDrugs;

  @override
  State<AddMedicationSearchScreen> createState() =>
      _AddMedicationSearchScreenState();
}

class _AddMedicationSearchScreenState extends State<AddMedicationSearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<Drug> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  bool _failed = false;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(_searchController.text);
    });
    // The clear button follows the text.
    setState(() {});
  }

  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    final token = ++_token;

    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
        _hasSearched = false;
        _failed = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _failed = false;
    });

    try {
      final search = widget.searchDrugs ?? DrugRepository.instance.searchDrugs;
      final results = await search(trimmed);
      if (!mounted || token != _token) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Medicine search failed — $e');
      if (!mounted || token != _token) return;
      setState(() {
        _results = [];
        _isLoading = false;
        _failed = true;
      });
    }
  }

  void _onDrugTap(Drug drug) {
    widget.onDrugSelected?.call(drug);
    Navigator.of(context).pop(drug);
  }

  void _clearSearch() {
    _searchController.clear();
    _performSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The Home header colour, edge to edge under the status bar.
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: ColoredBox(
              color: AppColors.headerDark,
              child: SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _buildHeader(),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _buildBody(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.medSearchTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('med-search-field'),
            controller: _searchController,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.medsSearchHint,
              hintStyle: const TextStyle(color: AppColors.fieldHint),
              prefixIcon: const Icon(Icons.search, color: AppColors.fieldHint),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      key: const Key('med-search-clear'),
                      tooltip: MaterialLocalizations.of(context)
                          .deleteButtonTooltip,
                      icon: const Icon(Icons.clear, color: AppColors.fieldHint),
                      onPressed: _clearSearch,
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surface,
              border: _border(AppColors.outline, 1.2),
              enabledBorder: _border(AppColors.outline, 1.2),
              focusedBorder: _border(AppColors.formAccent, 1.6),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return _message(Icons.error_outline_rounded, null, retry: true);
    }
    if (_results.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _results.length,
      itemBuilder: (context, index) => _buildDrugItem(_results[index]),
    );
  }

  Widget _buildEmptyState() => _message(
    _hasSearched ? Icons.search_off_rounded : Icons.medication_rounded,
    _hasSearched,
  );

  /// The centred message of the empty, no-result and failed states. [found]
  /// false = nothing typed yet; true = nothing found; null = the search failed.
  Widget _message(IconData icon, bool? found, {bool retry = false}) {
    final l10n = AppLocalizations.of(context);
    final title = found == null
        ? l10n.addMedSearchFailed
        : found
        ? l10n.addMedNoResultsTitle
        : l10n.addMedEmptyTitle;
    final subtitle = found == null
        ? null
        : found
        ? l10n.medSearchTryOther
        : l10n.medSearchStart;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 80, color: AppColors.fieldHint),
            const SizedBox(height: 16),
            Text(
              title,
              key: Key(
                found == null
                    ? 'med-search-failed'
                    : found
                    ? 'med-search-none'
                    : 'med-search-start',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (retry) ...[
              const SizedBox(height: 12),
              TextButton(
                key: const Key('med-search-retry'),
                onPressed: () => _performSearch(_searchController.text),
                child: Text(l10n.appErrorRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDrugItem(Drug drug) {
    final details = [
      if (drug.hasStrength) drug.strength!,
      if (drug.hasDoseForm) drug.doseForm!,
    ].join(' • ');

    return Semantics(
      button: true,
      label: details.isEmpty ? drug.name : '${drug.name}, $details',
      excludeSemantics: true,
      onTap: () => _onDrugTap(drug),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
        child: InkWell(
          key: Key('med-search-result-${drug.rxcui}'),
          onTap: () => _onDrugTap(drug),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.formAccent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      color: AppColors.formAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drug.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (details.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            details,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
