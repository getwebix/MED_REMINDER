import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/reminders/alarm_profiles.dart';
import '../../core/services/reminder_scheduler.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';

/// The phone side of the card; tests use a fake.
class SharedAlarmsSource {
  const SharedAlarmsSource();

  /// Profiles shared with this account whose doses it may record, each with
  /// whether it rings here.
  Future<List<(AlarmProfile, bool)>> load() async {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null || uid.isEmpty) return const [];
    final on = await AlarmProfiles.sharedOn(uid);
    return [
      for (final p in await AlarmProfiles.load(uid))
        if (!p.own && p.canLog) (p, on.contains(p.id)),
    ];
  }

  Future<void> set(String profileId, bool on) async {
    final uid = AuthRepository.instance.currentUid;
    if (uid == null || uid.isEmpty) throw StateError('signed out');
    await AlarmProfiles.setShared(uid, profileId, on);
    unawaited(ReminderScheduler.instance.rescheduleAll());
  }
}

/// One switch per person you look after. Hidden when there is none.
class SharedAlarmsCard extends StatefulWidget {
  const SharedAlarmsCard({super.key, this.source = const SharedAlarmsSource()});

  final SharedAlarmsSource source;

  @override
  State<SharedAlarmsCard> createState() => _SharedAlarmsCardState();
}

class _SharedAlarmsCardState extends State<SharedAlarmsCard> {
  List<AlarmProfile> _people = const [];
  final Set<String> _on = {};
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await widget.source.load();
      if (!mounted) return;
      setState(() {
        _people = [for (final row in rows) row.$1];
        _on.addAll([
          for (final row in rows)
            if (row.$2) row.$1.id,
        ]);
      });
    } catch (e) {
      debugPrint('SharedAlarmsCard: not loaded (${e.runtimeType})');
    }
  }

  Future<void> _set(String id, bool on) async {
    setState(() => _failed = false);
    try {
      await widget.source.set(id, on);
      if (!mounted) return;
      setState(() => on ? _on.add(id) : _on.remove(id));
    } catch (e) {
      debugPrint('SharedAlarmsCard: not saved (${e.runtimeType})');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_people.isEmpty) return const SizedBox.shrink();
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
                  l10n.sharedAlarmsTitle,
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.sharedAlarmsBody,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              for (final p in _people)
                SwitchListTile(
                  key: Key('shared-alarm-${p.id}'),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primary,
                  title: Text(p.name),
                  value: _on.contains(p.id),
                  onChanged: (v) => _set(p.id, v),
                ),
              if (_failed) Text(l10n.alarmActionFailed),
            ],
          ),
        ),
      ),
    );
  }
}
