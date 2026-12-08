import 'dart:async';

import 'package:flutter/material.dart';

import '../core/reminders/dose_alarm_controller.dart';
import '../core/services/reminder_action_queue.dart';
import '../features/home/dose_alarm_screen.dart';

/// Puts the alarm screen in place of the whole app while an alarm is on. The
/// app underneath is neither painted, touchable nor read out, because the
/// alarm may be showing over the lock screen.
class DoseAlarmHost extends StatefulWidget {
  const DoseAlarmHost({super.key, required this.child, this.controller});

  final Widget child;
  final DoseAlarmController? controller;

  @override
  State<DoseAlarmHost> createState() => _DoseAlarmHostState();
}

class _DoseAlarmHostState extends State<DoseAlarmHost> {
  late final DoseAlarmController _alarm =
      widget.controller ?? DoseAlarmController.instance;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _alarm.addListener(_changed);
    if (_alarm.active) _changed();
  }

  @override
  void dispose() {
    _alarm.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (_alarm.active) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (!_shown) {
        _shown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          // Give the frame time to reach the screen before the cover goes.
          await Future<void>.delayed(const Duration(milliseconds: 300));
          if (_alarm.active) await _alarm.window.shown();
        });
      }
    } else {
      _shown = false;
    }
    setState(() {});
  }

  static const Map<AlarmAnswer, String> _actions = {
    AlarmAnswer.taken: 'taken',
    AlarmAnswer.snooze: 'snooze',
    AlarmAnswer.skipped: 'skipped',
  };

  @override
  Widget build(BuildContext context) {
    final requests = _alarm.requests;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: _alarm.active,
          child: ExcludeFocus(excluding: _alarm.active, child: widget.child),
        ),
        if (_alarm.active)
          DoseAlarmScreen(
            doses: [
              for (final r in requests)
                AlarmDose(
                  id: r.doseId,
                  medName: r.medName,
                  doseLabel: r.doseLabel,
                  time: r.at,
                  person: r.person,
                ),
            ],
            hideNames: requests.any((r) => r.hide),
            snoozeMinutes: ReminderActionQueue.snoozeMinutes,
            onAnswer: (dose, answer) =>
                _alarm.answer(dose.id, _actions[answer]!),
            onDone: () => unawaited(_alarm.finish()),
            onOpenApp: () => unawaited(_alarm.openApp()),
          ),
      ],
    );
  }
}
