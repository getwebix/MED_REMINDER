import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/schedule.dart';
import 'schedule_label.dart';
import 'time_wheel_sheet.dart';

/// The screen where a medicine's schedule is set. It returns a [Schedule]
/// with `Navigator.pop` when the person taps Save (null when they leave).
///
/// The five kinds of schedule:
///  * daily: every day at the chosen times;
///  * weekdays: chosen days of the week, at the chosen times;
///  * cyclical: some days on, some days off, from a start date;
///  * as needed (PRN): no times;
///  * taper: steps that last some days each, with their own dose and times.
///
/// Only what belongs to the chosen kind is saved: switching from one kind to
/// another does not leave the first kind's days, cycle or steps in the result.
/// A taper has no times of its own, so the times of its steps are saved as the
/// schedule's times (the rules ask every schedule except as-needed for times).
class SchedulePickerScreen extends StatefulWidget {
  /// The schedule to change (null = a new one).
  final Schedule? initialSchedule;

  const SchedulePickerScreen({super.key, this.initialSchedule});

  @override
  State<SchedulePickerScreen> createState() => _SchedulePickerScreenState();
}

class _SchedulePickerScreenState extends State<SchedulePickerScreen> {
  ScheduleType _selectedType = ScheduleType.daily;
  List<String> _times = [];
  List<int> _weekdays = [];
  int? _cycleOn;
  int? _cycleOff;
  DateTime? _cycleStart;
  List<TaperStep> _taperSteps = [];

  /// One key per taper step, so a step keeps its typed numbers when another
  /// step is removed.
  List<Key> _stepKeys = [];

  MealRelation _mealRelation = MealRelation.noRelation;
  late DateTime _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    final s = widget.initialSchedule;
    if (s != null) {
      _selectedType = s.type;
      _times = _sortedUnique(s.times);
      _weekdays = List.from(s.weekdays);
      _cycleOn = s.cycleOn;
      _cycleOff = s.cycleOff;
      _cycleStart = s.cycleStart;
      _taperSteps = List.from(s.taperSteps);
      _stepKeys = [for (final _ in _taperSteps) UniqueKey()];
      _mealRelation = s.mealRelation;
      _startDate = s.startDate;
      _endDate = s.endDate;
    } else {
      _startDate = DateTime.now();
    }
  }

  static List<String> _sortedUnique(Iterable<String> times) {
    return times.toSet().toList()..sort();
  }

  // ============================================================
  // SAVE
  // ============================================================

  /// The schedule with only what belongs to the chosen kind.
  Schedule _build() {
    final type = _selectedType;
    final usesTimes =
        type == ScheduleType.daily ||
        type == ScheduleType.weekdays ||
        type == ScheduleType.cyclical;
    final stepTimes = _sortedUnique([
      for (final step in _taperSteps) ...step.times,
    ]);

    return Schedule(
      type: type,
      times: usesTimes
          ? _times
          : type == ScheduleType.taper
          ? stepTimes
          : const [],
      weekdays: type == ScheduleType.weekdays ? _weekdays : const [],
      cycleOn: type == ScheduleType.cyclical ? _cycleOn : null,
      cycleOff: type == ScheduleType.cyclical ? _cycleOff : null,
      cycleStart: type == ScheduleType.cyclical ? _cycleStart : null,
      taperSteps: type == ScheduleType.taper ? _taperSteps : const [],
      mealRelation: _mealRelation,
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  void _save() {
    final schedule = _build();
    final problem = schedule.problem;
    if (problem != null) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ScheduleWords.problemText(l10n, problem)),
            backgroundColor: AppColors.error,
          ),
        );
      return;
    }
    Navigator.of(context).pop(schedule);
  }

  void _selectType(ScheduleType type) {
    setState(() {
      _selectedType = type;
      // A cycle needs a start date: begin it on the start date of the
      // schedule (shown in the field, and changeable).
      if (type == ScheduleType.cyclical) _cycleStart ??= _startDate;
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.schedTitle),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          TextButton(
            key: const Key('sched-save'),
            onPressed: _save,
            child: Text(
              l10n.schedSave,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(l10n.schedTypeTitle),
                const SizedBox(height: 12),
                for (final type in ScheduleType.values) _typeCard(type, l10n),
                const SizedBox(height: 12),
                ..._typeFields(l10n),
                const SizedBox(height: 20),
                _heading(l10n.schedMealTitle),
                const SizedBox(height: 12),
                _mealDropdown(l10n),
                const SizedBox(height: 20),
                _heading(l10n.schedDuration),
                const SizedBox(height: 12),
                _dateField(
                  fieldKey: const Key('sched-start'),
                  label: l10n.schedStartDate,
                  value: _startDate,
                  onPicked: (date) => setState(() => _startDate = date),
                ),
                const SizedBox(height: 12),
                _dateField(
                  fieldKey: const Key('sched-end'),
                  label: l10n.schedEndDate,
                  value: _endDate,
                  onPicked: (date) => setState(() => _endDate = date),
                  onCleared: () => setState(() => _endDate = null),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  // ============================================================
  // KIND OF SCHEDULE
  // ============================================================

  Widget _typeCard(ScheduleType type, AppLocalizations l10n) {
    final isSelected = type == _selectedType;
    final label = ScheduleWords.typeLabel(l10n, type);
    final description = ScheduleWords.typeDescription(l10n, type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label. $description',
        excludeSemantics: true,
        onTap: () => _selectType(type),
        child: InkWell(
          key: Key('sched-type-${type.name}'),
          onTap: () => _selectType(type),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.formAccent.withValues(alpha: 0.08)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.formAccent : AppColors.outline,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? AppColors.formAccent
                      : AppColors.fieldHint,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.formAccent
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _typeFields(AppLocalizations l10n) {
    switch (_selectedType) {
      case ScheduleType.daily:
        return [_timesSection(l10n)];
      case ScheduleType.weekdays:
        return [
          _weekdaysSection(l10n),
          const SizedBox(height: 16),
          _timesSection(l10n),
        ];
      case ScheduleType.cyclical:
        return [
          _cycleSection(l10n),
          const SizedBox(height: 16),
          _timesSection(l10n),
        ];
      case ScheduleType.prn:
        return [_prnCard(l10n)];
      case ScheduleType.taper:
        return [_taperSection(l10n)];
    }
  }

  // ============================================================
  // TIMES
  // ============================================================

  Widget _sectionHeader(String title, String action, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: _heading(title)),
        // Flexible: a long label shortens instead of overflowing.
        Flexible(
          child: TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add, size: 18),
            label: Text(action, maxLines: 1, overflow: TextOverflow.ellipsis),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.formAccent,
              minimumSize: const Size(48, 48),
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyBox(String text, Key key) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.fieldHint, fontSize: 13),
      ),
    );
  }

  /// An added time: tap it to change it, x to remove it.
  Widget _timeChip(
    String hhmm,
    VoidCallback onDelete, {
    required VoidCallback onEdit,
    double size = 14,
  }) {
    return InputChip(
      key: Key('sched-time-$hhmm'),
      onPressed: onEdit,
      tooltip: AppLocalizations.of(context).schedEditTime,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      avatar: const Icon(Icons.schedule, size: 16, color: AppColors.formAccent),
      label: Text(
        ScheduleWords.time(context, hhmm),
        style: TextStyle(fontSize: size),
      ),
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.outline),
      deleteIcon: const Icon(Icons.close, size: 18),
      deleteButtonTooltipMessage: MaterialLocalizations.of(context)
          .deleteButtonTooltip,
      onDeleted: onDelete,
    );
  }

  Widget _timesSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(l10n.schedTimes, l10n.schedAddTime, _addTime),
        const SizedBox(height: 8),
        if (_times.isEmpty)
          _emptyBox(l10n.schedNoTimes, const Key('sched-no-times'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final time in _times)
                _timeChip(
                  time,
                  () => setState(() => _times.remove(time)),
                  onEdit: () => _editTime(time),
                ),
            ],
          ),
        const SizedBox(height: 6),
        Text(
          l10n.schedEditTimeHint,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Future<String?> _pickTime({String? initial}) {
    final l10n = AppLocalizations.of(context);
    return showTimeWheel(
      context,
      title: initial == null ? l10n.schedPickTimeHelp : l10n.schedEditTime,
      initial: initial,
    );
  }

  /// Changes an added time (the list stays sorted, with no repeats).
  Future<void> _editTime(String old) async {
    final time = await _pickTime(initial: old);
    if (time == null || time == old || !mounted) return;
    setState(
      () => _times = _sortedUnique([..._times.where((t) => t != old), time]),
    );
  }

  Future<void> _addTime() async {
    final time = await _pickTime();
    if (time == null || !mounted) return;
    setState(() => _times = _sortedUnique([..._times, time]));
  }

  // ============================================================
  // DAYS OF THE WEEK
  // ============================================================

  Widget _weekdaysSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(l10n.schedDaysOfWeek),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 1; day <= 7; day++)
              ChoiceChip(
                key: Key('sched-day-$day'),
                label: Text(ScheduleWords.weekday(context, day)),
                selected: _weekdays.contains(day),
                selectedColor: AppColors.formAccent,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: _weekdays.contains(day)
                      ? Colors.white
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _weekdays
                        ..add(day)
                        ..sort();
                    } else {
                      _weekdays.remove(day);
                    }
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // CYCLE
  // ============================================================

  Widget _cycleSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(l10n.schedCycleTitle),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _numberField(
                fieldKey: const Key('sched-cycle-on'),
                label: l10n.schedDaysOn,
                text: _cycleOn?.toString() ?? '',
                hint: l10n.schedExample('21'),
                onChanged: (text) => _cycleOn = int.tryParse(text),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _numberField(
                fieldKey: const Key('sched-cycle-off'),
                label: l10n.schedDaysOff,
                text: _cycleOff?.toString() ?? '',
                hint: l10n.schedExample('7'),
                onChanged: (text) => _cycleOff = int.tryParse(text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _dateField(
          fieldKey: const Key('sched-cycle-start'),
          label: l10n.schedCycleStart,
          value: _cycleStart,
          onPicked: (date) => setState(() => _cycleStart = date),
        ),
      ],
    );
  }

  // ============================================================
  // AS NEEDED
  // ============================================================

  Widget _prnCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.formAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.formAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.formAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.schedTypePrn,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.formAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.schedPrnBody,
                  key: const Key('sched-prn-body'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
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
  // TAPER
  // ============================================================

  Widget _taperSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(l10n.schedTaperTitle, l10n.schedAddStep, _addTaperStep),
        const SizedBox(height: 8),
        if (_taperSteps.isEmpty)
          _emptyBox(l10n.schedNoSteps, const Key('sched-no-steps'))
        else
          for (var i = 0; i < _taperSteps.length; i++)
            _taperStepCard(i, _taperSteps[i], l10n),
      ],
    );
  }

  Widget _taperStepCard(int index, TaperStep step, AppLocalizations l10n) {
    return Card(
      key: _stepKeys[index],
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.schedStepN(index + 1),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  key: Key('sched-step-delete-$index'),
                  tooltip: l10n.schedDeleteStep(index + 1),
                  icon: const Icon(Icons.delete_outline, size: 22),
                  color: AppColors.error,
                  onPressed: () => setState(() {
                    _taperSteps.removeAt(index);
                    _stepKeys.removeAt(index);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _numberField(
                    fieldKey: Key('sched-step-days-$index'),
                    label: l10n.schedStepDays,
                    text: step.days.toString(),
                    hint: l10n.schedExample('7'),
                    onChanged: (text) => _updateStep(
                      index,
                      _taperSteps[index].copyWith(
                        days: int.tryParse(text) ?? 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _numberField(
                    fieldKey: Key('sched-step-dose-$index'),
                    label: l10n.schedStepDose,
                    text: _formatDose(step.doseAmount),
                    hint: l10n.schedExample('2.5'),
                    decimal: true,
                    onChanged: (text) => _updateStep(
                      index,
                      _taperSteps[index].copyWith(
                        doseAmount:
                            double.tryParse(text.replaceAll(',', '.')) ?? 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final time in step.times)
                  _timeChip(
                    time,
                    () => _updateStep(
                      index,
                      step.copyWith(
                        times: step.times.where((t) => t != time).toList(),
                      ),
                      rebuild: true,
                    ),
                    onEdit: () => _editStepTime(index, time),
                    size: 12,
                  ),
                ActionChip(
                  key: Key('sched-step-addtime-$index'),
                  label: Text(
                    l10n.schedAddStepTime,
                    style: const TextStyle(fontSize: 12),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: () => _addTimeToStep(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDose(double dose) {
    if (dose == dose.truncateToDouble()) return dose.toInt().toString();
    return dose.toString();
  }

  void _addTaperStep() {
    setState(() {
      _taperSteps.add(
        const TaperStep(days: 7, doseAmount: 1, times: ['08:00']),
      );
      _stepKeys.add(UniqueKey());
    });
  }

  /// Saves a changed step. The number fields keep their own text, so typing
  /// does not rebuild them; [rebuild] is for changes the screen must show.
  void _updateStep(int index, TaperStep updated, {bool rebuild = false}) {
    if (rebuild) {
      setState(() => _taperSteps[index] = updated);
    } else {
      _taperSteps[index] = updated;
    }
  }

  Future<void> _editStepTime(int index, String old) async {
    final time = await _pickTime(initial: old);
    if (time == null || time == old || !mounted) return;
    final step = _taperSteps[index];
    _updateStep(
      index,
      step.copyWith(
        times: _sortedUnique([...step.times.where((t) => t != old), time]),
      ),
      rebuild: true,
    );
  }

  Future<void> _addTimeToStep(int index) async {
    final time = await _pickTime();
    if (time == null || !mounted) return;
    final step = _taperSteps[index];
    _updateStep(
      index,
      step.copyWith(times: _sortedUnique([...step.times, time])),
      rebuild: true,
    );
  }

  // ============================================================
  // MEAL RELATION
  // ============================================================

  Widget _mealDropdown(AppLocalizations l10n) {
    return DropdownButtonFormField<MealRelation>(
      key: const Key('sched-meal'),
      initialValue: _mealRelation,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      items: [
        for (final relation in MealRelation.values)
          DropdownMenuItem(
            value: relation,
            child: Text(ScheduleWords.mealLabel(l10n, relation)),
          ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _mealRelation = value);
      },
    );
  }

  // ============================================================
  // FIELDS
  // ============================================================

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  /// A field for a whole number (or a decimal one). It keeps its own text; the
  /// number is handed to [onChanged] as typed, without rebuilding the screen.
  Widget _numberField({
    required Key fieldKey,
    required String label,
    required String text,
    required ValueChanged<String> onChanged,
    String? hint,
    bool decimal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        TextFormField(
          key: fieldKey,
          initialValue: text,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
            ),
          ],
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.fieldHint),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _dateField({
    required Key fieldKey,
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onPicked,
    VoidCallback? onCleared,
  }) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  key: fieldKey,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: value ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) onPicked(picked);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: AppColors.fieldHint,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              value != null
                                  ? ScheduleWords.date(context, value)
                                  : l10n.schedSelectDate,
                              style: TextStyle(
                                color: value != null
                                    ? AppColors.textPrimary
                                    : AppColors.fieldHint,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onCleared != null && value != null)
                IconButton(
                  key: Key('${(fieldKey as ValueKey).value}-clear'),
                  tooltip: l10n.schedClearDate,
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: onCleared,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
