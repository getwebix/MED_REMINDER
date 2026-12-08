import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/reminders/alarm_style.dart';
import '../../core/services/reminder_scheduler.dart';
import '../../l10n/app_localizations.dart';

/// The phone side of the card; tests use a fake.
class AlarmStyleSource {
  const AlarmStyleSource();

  Future<bool> isAlarm() => AlarmStyle.isAlarm();

  /// Saves and writes the waiting reminders again in the new way.
  Future<void> setAlarm(bool alarm) async {
    await AlarmStyle.setAlarm(alarm);
    unawaited(ReminderScheduler.instance.rescheduleAll());
  }

  Future<bool> notificationsAllowed() =>
      ReminderScheduler.instance.notificationsAllowed();

  Future<void> sendTest() => ReminderScheduler.instance.sendTestReminder();
}

/// "Alarm" or "Notification only", and a button to try it.
class AlarmStyleCard extends StatefulWidget {
  const AlarmStyleCard({super.key, this.source = const AlarmStyleSource()});

  final AlarmStyleSource source;

  @override
  State<AlarmStyleCard> createState() => _AlarmStyleCardState();
}

class _AlarmStyleCardState extends State<AlarmStyleCard> {
  bool? _alarm;
  bool _busy = false;
  String Function(AppLocalizations)? _message;

  @override
  void initState() {
    super.initState();
    widget.source.isAlarm().then((value) {
      if (mounted) setState(() => _alarm = value);
    });
  }

  Future<void> _choose(bool alarm) async {
    if (_busy || _alarm == alarm) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.source.setAlarm(alarm);
      _alarm = alarm;
    } catch (e) {
      debugPrint('AlarmStyleCard: not saved (${e.runtimeType})');
      _message = (l10n) => l10n.alarmActionFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _test() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (await widget.source.notificationsAllowed()) {
        await widget.source.sendTest();
        _message = (l10n) => l10n.alarmTestSent;
      } else {
        _message = (l10n) => l10n.alarmTestNotAllowed;
      }
    } catch (e) {
      debugPrint('AlarmStyleCard: test failed (${e.runtimeType})');
      _message = (l10n) => l10n.alarmTestFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.alarmStyleSection,
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _choice(
                const Key('alarm-style-alarm'),
                true,
                l10n.alarmStyleAlarm,
                l10n.alarmStyleAlarmDesc,
              ),
              _choice(
                const Key('alarm-style-notify'),
                false,
                l10n.alarmStyleNotify,
                l10n.alarmStyleNotifyDesc,
              ),
              Text(
                l10n.alarmStylePhoneOnly,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('alarm-style-test'),
                onPressed: _busy || _alarm == null ? null : _test,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.alarm),
                label: Text(l10n.alarmTestButton, textAlign: TextAlign.center),
              ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_message!(l10n), textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choice(Key key, bool value, String title, String description) {
    final selected = _alarm == value;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: ListTile(
        key: key,
        contentPadding: EdgeInsets.zero,
        onTap: _alarm == null ? null : () => _choose(value),
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppColors.primary : AppColors.textSecondary,
        ),
        title: Text(title),
        subtitle: Text(description),
      ),
    );
  }
}
