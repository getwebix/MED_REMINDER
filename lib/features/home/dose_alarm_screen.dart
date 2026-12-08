import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// One medicine whose alarm is ringing.
class AlarmDose {
  const AlarmDose({
    required this.id,
    required this.medName,
    required this.doseLabel,
    required this.time,
    this.person,
  });

  final String? person;

  final String id;
  final String medName;
  final String doseLabel;
  final DateTime time;
}

enum AlarmAnswer { taken, snooze, skipped }

/// The full-screen medicine alarm: every dose that is due, each with Taken,
/// Snooze and Skip. It knows nothing about storage or navigation, so that it
/// can be shown over a locked phone without reaching any other app data.
class DoseAlarmScreen extends StatefulWidget {
  const DoseAlarmScreen({
    super.key,
    required this.doses,
    required this.hideNames,
    required this.snoozeMinutes,
    required this.onAnswer,
    required this.onDone,
    this.onOpenApp,
  });

  final List<AlarmDose> doses;

  /// The lock screen privacy setting: no medicine name or dose is shown.
  final bool hideNames;
  final int snoozeMinutes;

  /// Records one answer. If it throws, the dose stays on screen.
  final Future<void> Function(AlarmDose dose, AlarmAnswer answer) onAnswer;

  /// Called once, when no dose is left to answer.
  final VoidCallback onDone;
  final VoidCallback? onOpenApp;

  @override
  State<DoseAlarmScreen> createState() => _DoseAlarmScreenState();
}

class _DoseAlarmScreenState extends State<DoseAlarmScreen> {
  final List<AlarmDose> _left = [];

  /// Numbers stay the same when an earlier card goes away.
  final Map<String, int> _numbers = {};
  final Set<String> _saving = {};
  String? _failedId;

  @override
  void initState() {
    super.initState();
    _addNew();
  }

  /// Another medicine can fall due while the screen is open.
  @override
  void didUpdateWidget(DoseAlarmScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _addNew();
  }

  void _addNew() {
    for (final dose in widget.doses) {
      if (_numbers.containsKey(dose.id)) continue;
      _numbers[dose.id] = _numbers.length + 1;
      _left.add(dose);
    }
  }

  Future<void> _answer(AlarmDose dose, AlarmAnswer answer) async {
    if (!_saving.add(dose.id)) return;
    setState(() => _failedId = null);
    try {
      await widget.onAnswer(dose, answer);
    } catch (e) {
      debugPrint('DoseAlarmScreen: answer not saved (${e.runtimeType})');
      if (mounted) {
        setState(() {
          _saving.remove(dose.id);
          _failedId = dose.id;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving.remove(dose.id);
      _left.removeWhere((d) => d.id == dose.id);
    });
    if (_left.isEmpty) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(locale);

    // Dark status bar icons on the light screen.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: _scaffold(l10n, time),
    );
  }

  Widget _scaffold(AppLocalizations l10n, DateFormat time) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            const Icon(Icons.alarm, size: 56, color: AppColors.primary),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                l10n.alarmScreenTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (final dose in _left) _card(l10n, time, dose),
            if (widget.onOpenApp != null)
              TextButton(
                onPressed: widget.onOpenApp,
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: AppColors.textTeal,
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(l10n.alarmOpenApp, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(AppLocalizations l10n, DateFormat time, AlarmDose dose) {
    final busy = _saving.contains(dose.id);
    final named = !widget.hideNames && dose.medName.trim().isNotEmpty;
    final title = named
        ? dose.medName.trim()
        : l10n.alarmHiddenItem(_numbers[dose.id]!);

    VoidCallback? press(AlarmAnswer answer) =>
        busy ? null : () => _answer(dose, answer);
    const buttonSize = Size.fromHeight(56);
    const buttonText = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

    return Container(
      key: ValueKey('alarm-${dose.id}'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dose.person != null)
            Text(
              dose.person!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textTeal,
              ),
            ),
          Text(
            time.format(dose.time.toLocal()),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (named && dose.doseLabel.trim().isNotEmpty)
            Text(
              dose.doseLabel.trim(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: press(AlarmAnswer.taken),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: buttonSize,
              textStyle: buttonText,
            ),
            icon: const Icon(Icons.check),
            label: Text(l10n.notifActionTaken, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: press(AlarmAnswer.snooze),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: buttonSize,
              textStyle: buttonText,
            ),
            icon: const Icon(Icons.snooze),
            label: Text(
              l10n.homeSheetSnooze(widget.snoozeMinutes),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: press(AlarmAnswer.skipped),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              minimumSize: buttonSize,
              textStyle: buttonText,
            ),
            icon: const Icon(Icons.skip_next),
            label: Text(l10n.notifActionSkip, textAlign: TextAlign.center),
          ),
          if (_failedId == dose.id)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.alarmActionFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
