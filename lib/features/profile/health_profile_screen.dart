import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../meds/interaction_checker.dart';
import '../../core/queued_write.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/onboarding_header.dart';
import '../../widgets/skeleton.dart';
import '../meds/allergies_data.dart';
import 'health_profile_source.dart';
import 'notification_setup_screen.dart';

/// Profile setup, step 1 of 3: conditions (tap cards) and known allergies
/// (add / remove chips) of the USER'S OWN profile. Everything is optional.
///
/// What is on file is loaded first; Continue saves the difference: the
/// conditions are replaced by the ones ticked, new allergies are added and
/// allergies the user removed are deleted. While the current data could not be
/// read, nothing is saved (saving then would wipe what is on file).
///
/// [source] and [onContinue] are for tests (null = Firestore and the next
/// setup screen).
class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({super.key, this.source, this.onContinue});

  final HealthProfileSource? source;

  /// Called to go on to the next setup step.
  final VoidCallback? onContinue;

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

/// The ready-made condition cards. The English name is what is stored (it
/// matches what older versions saved); the card shows it in the app language.
class _Ready {
  const _Ready(this.stored, this.emoji, this.color, this.label);

  final String stored;
  final String emoji;
  final Color color;
  final String Function(AppLocalizations l10n) label;
}

final List<_Ready> _ready = [
  _Ready('Diabetes', '🩸', const Color(0xFFE8F0FB), (l) => l.hpCondDiabetes),
  _Ready(
    'Hypertension',
    '🩺',
    const Color(0xFFE0F2EE),
    (l) => l.hpCondHypertension,
  ),
  _Ready(
    'Heart Disease',
    '❤️',
    const Color(0xFFFCE4EA),
    (l) => l.hpCondHeartDisease,
  ),
  _Ready('Thyroid', '📋', const Color(0xFFFDF3DC), (l) => l.hpCondThyroid),
  _Ready('Asthma', '🫁', const Color(0xFFE8F0FB), (l) => l.hpCondAsthma),
  _Ready(
    'Depression',
    '💊',
    const Color(0xFFF3E8FB),
    (l) => l.hpCondDepression,
  ),
];

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  late final HealthProfileSource _source =
      widget.source ?? FirebaseHealthProfileSource();

  static const int _conditionMax = 50;
  static const int _allergyMax = 100;

  final _allergyController = TextEditingController();

  /// Stored names of the conditions ticked.
  final Set<String> _selected = {};

  /// Conditions that are not ready-made cards (typed by the user, now or in
  /// an earlier session), shown as extra cards.
  final List<String> _extraConditions = [];

  /// The allergies shown as chips, and which of them were already on file.
  final List<String> _allergies = [];
  List<AllergyRecord> _onFile = const [];

  String? _profileId;
  bool _loading = true;
  bool _loadFailed = false;
  bool _noProfile = false;
  bool _saving = false;
  String? _allergyError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _allergyController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _noProfile = false;
    });
    try {
      final data = await _source.load();
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (data == null) {
          _noProfile = true;
          return;
        }
        _profileId = data.profileId;
        _selected
          ..clear()
          ..addAll(data.conditions);
        _extraConditions
          ..clear()
          ..addAll(
            data.conditions.where(
              (c) =>
                  !_ready.any((r) => r.stored.toLowerCase() == c.toLowerCase()),
            ),
          );
        _onFile = data.allergies;
        _allergies
          ..clear()
          ..addAll(data.allergies.map((a) => a.name));
      });
    } catch (e) {
      debugPrint('HealthProfile: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  // ============================================================
  // CONDITIONS
  // ============================================================

  void _toggleCondition(String stored) {
    setState(() {
      if (!_selected.remove(stored)) _selected.add(stored);
    });
  }

  /// Adds a typed condition and ticks it. A name that is already a card (in
  /// any capitalisation) just ticks that card. Returns an error text, or null.
  String? _addCustomCondition(String name, AppLocalizations l10n) {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) return l10n.hpConditionEmpty;

    final lower = clean.toLowerCase();
    String? existing;
    for (final r in _ready) {
      if (r.stored.toLowerCase() == lower ||
          r.label(l10n).toLowerCase() == lower) {
        existing = r.stored;
      }
    }
    for (final c in _extraConditions) {
      if (c.toLowerCase() == lower) existing = c;
    }

    setState(() {
      if (existing != null) {
        _selected.add(existing);
      } else {
        _extraConditions.add(clean);
        _selected.add(clean);
      }
    });
    return null;
  }

  void _showAddConditionSheet() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddConditionSheet(
        maxLength: _conditionMax,
        // Adds the condition; returns an error text, or null when it worked.
        onAdd: (text) => _addCustomCondition(text, l10n),
      ),
    );
  }

  // ============================================================
  // ALLERGIES
  // ============================================================

  /// The same allergen by name (capitals, spaces, strength and form ignored).
  static bool _sameAllergen(String a, String b) {
    final x = InteractionChecker.baseName(a);
    final y = InteractionChecker.baseName(b);
    if (x.isNotEmpty && y.isNotEmpty) return x == y;
    return a.trim().toLowerCase() == b.trim().toLowerCase();
  }

  void _addAllergy() {
    final l10n = AppLocalizations.of(context);
    final value = _allergyController.text.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (value.isEmpty) {
      setState(() => _allergyError = l10n.hpAllergyEmpty);
      return;
    }
    if (_allergies.any((a) => _sameAllergen(a, value))) {
      setState(() => _allergyError = l10n.hpAllergyDuplicate(value));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _allergies.add(value);
      _allergyError = null;
    });
    _allergyController.clear();
  }

  void _removeAllergy(String allergy) {
    setState(() => _allergies.remove(allergy));
  }

  // ============================================================
  // CONTINUE
  // ============================================================

  void _goOn() {
    final callback = widget.onContinue;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationSetupScreen()));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (_saving || _loading) return;
    final l10n = AppLocalizations.of(context);

    // Nothing is saved over data that was never read.
    final profileId = _profileId;
    if (_loadFailed || _noProfile || profileId == null) {
      _showMessage(_noProfile ? l10n.hpNoProfile : l10n.hpLoadFailed);
      return;
    }

    // The difference to what is on file.
    final toAdd = [
      for (final a in _allergies)
        if (!_onFile.any((f) => _sameAllergen(f.name, a))) a,
    ];
    final toRemove = [
      for (final f in _onFile)
        if (!_allergies.any((a) => _sameAllergen(f.name, a))) f.id,
    ];

    setState(() => _saving = true);
    SaveOutcome outcome;
    try {
      outcome = await _source.save(
        profileId: profileId,
        conditions: _selected.toList(),
        addAllergies: toAdd,
        removeAllergyIds: toRemove,
      );
    } catch (e) {
      debugPrint('HealthProfile: save failed — $e');
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(l10n.hpSaveFailed);
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (outcome == SaveOutcome.queued) _showMessage(l10n.savedQueuedNotice);
    _goOn();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  OnboardingHeader(
                    step: 1,
                    totalSteps: 3,
                    onBack: () => Navigator.of(context).maybePop(),
                    // Skip goes on to the next setup step (this screen can be
                    // the first one after sign-in: nothing to go back to).
                    onSkip: _goOn,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.hpTitle,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.hpSubtitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.formSubtitle,
                            ),
                          ),
                          const SizedBox(height: 22),
                          if (_loading)
                            const SkeletonList(count: 3)
                          else if (_loadFailed || _noProfile)
                            _buildLoadProblem(l10n)
                          else ...[
                            _buildConditions(l10n),
                            const SizedBox(height: 26),
                            _buildAllergies(l10n),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomButton.classic(
                    label: _saving ? l10n.hpSaving : l10n.hpContinue,
                    trailingIcon: Icons.arrow_forward,
                    radius: 16,
                    elevation: 0,
                    onPressed: (_saving || _loading) ? null : _continue,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadProblem(AppLocalizations l10n) {
    return Padding(
      key: const Key('hp-load-problem'),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppColors.fieldHint,
            size: 42,
          ),
          const SizedBox(height: 10),
          Text(
            _noProfile ? l10n.hpNoProfile : l10n.hpLoadFailed,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('hp-retry'),
            onPressed: _load,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            child: Text(l10n.hpRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildConditions(AppLocalizations l10n) {
    final cards = <Widget>[
      for (final r in _ready)
        _ConditionCard(
          key: Key('hp-cond-${r.stored}'),
          label: r.label(l10n),
          emoji: r.emoji,
          badgeColor: r.color,
          selected: _selected.contains(r.stored),
          onTap: () => _toggleCondition(r.stored),
        ),
      for (final c in _extraConditions)
        _ConditionCard(
          key: Key('hp-cond-$c'),
          label: c,
          emoji: '🏥',
          badgeColor: AppColors.primaryLight,
          selected: _selected.contains(c),
          onTap: () => _toggleCondition(c),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(l10n.hpCommonConditions),
        const SizedBox(height: 12),
        // Two columns; a card grows with its text (no fixed ratio).
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in cards) SizedBox(width: width, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('hp-add-condition'),
            onPressed: _showAddConditionSheet,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            icon: const Icon(Icons.add, size: 18, color: AppColors.formAccent),
            label: Text(
              l10n.hpAddOther,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.formAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllergies(AppLocalizations l10n) {
    final hasError = _allergyError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(l10n.hpKnownAllergies),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('hp-allergy-input'),
                controller: _allergyController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addAllergy(),
                onChanged: (_) {
                  if (_allergyError != null) {
                    setState(() => _allergyError = null);
                  }
                },
                inputFormatters: [
                  LengthLimitingTextInputFormatter(_allergyMax),
                ],
                decoration: InputDecoration(
                  hintText: l10n.hpAllergyHint,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.fieldHint,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 22,
                    color: AppColors.fieldHint,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : AppColors.outline,
                      width: 1.3,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : AppColors.formAccent,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: l10n.hpAddAllergy,
              child: Semantics(
                button: true,
                label: l10n.hpAddAllergy,
                excludeSemantics: true,
                child: Material(
                  color: AppColors.formAccent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('hp-allergy-add'),
                    customBorder: const CircleBorder(),
                    onTap: _addAllergy,
                    child: const SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              _allergyError!,
              key: const Key('hp-allergy-error'),
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
        if (_allergies.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final allergy in _allergies)
                _buildAllergyChip(allergy, l10n),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.hpAllergyNote,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildAllergyChip(String allergy, AppLocalizations l10n) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsetsDirectional.only(start: 14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              allergy,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            key: Key('hp-allergy-remove-$allergy'),
            tooltip: l10n.hpRemoveAllergy(allergy),
            onPressed: () => _removeAllergy(allergy),
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            icon: const Icon(
              Icons.close,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: AppColors.fieldHint,
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({
    super.key,
    required this.label,
    required this.emoji,
    required this.badgeColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final Color badgeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.successBackground : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.formAccent : AppColors.outline,
              width: selected ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 17)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.formAccent,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "add a condition" sheet. It owns its text controller, so the controller
/// is disposed only when the sheet (and its closing animation) is really gone.
class _AddConditionSheet extends StatefulWidget {
  const _AddConditionSheet({required this.maxLength, required this.onAdd});

  final int maxLength;
  final String? Function(String text) onAdd;

  @override
  State<_AddConditionSheet> createState() => _AddConditionSheetState();
}

class _AddConditionSheetState extends State<_AddConditionSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final problem = widget.onAdd(_controller.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.barEmpty,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.hpAddConditionTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('hp-condition-input'),
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
              decoration: InputDecoration(
                labelText: l10n.hpConditionName,
                hintText: l10n.hpConditionHint,
                errorText: _error,
                prefixIcon: const Icon(Icons.healing_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 18),
            CustomButton.classic(
              label: l10n.hpAddConditionTitle,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
