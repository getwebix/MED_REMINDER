import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'alarm_style_card.dart';
import 'shared_alarms_card.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../models/notification_settings.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_toggle_switch.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'notifications_source.dart';
import 'reminder_readiness_card.dart';

/// Settings → Notifications: dose reminders, how long to wait before
/// reminding again, quiet hours, and hiding medicine names on the lock screen.
///
/// Only what the app really acts on is offered: dose reminders (and their
/// repeat), quiet hours and the lock-screen privacy. Refill and caregiver
/// alerts have no switch here because nothing in the app reads one (caregiver
/// alerts need a server push, which this plan does not have); their saved
/// values are left as they are.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.source, this.readiness});

  /// Where the preferences come from and go to (null = the real one).
  final NotificationsSource? source;

  /// For tests: replaces the "reminders may not ring on time" card, which asks
  /// the phone about its permissions.
  @visibleForTesting
  final Widget? readiness;

  /// The choices of "Re-remind after", in minutes.
  static const List<int> escalationChoices = [5, 10, 15, 30];

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsSource _source =
      widget.source ?? const FirebaseNotificationsSource();

  /// What is saved (null until read).
  NotificationSettings? _saved;

  bool _doseEnabled = true;
  int _escalationMinutes = 10;
  bool _quietHoursEnabled = false;
  bool _hideNames = true;

  bool _loading = true;
  Object? _error;
  bool _saving = false;
  bool _justSaved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = _source.uid;
    if (uid == null || uid.isEmpty) {
      setState(() {
        _loading = false;
        _error = StateError('No signed-in person');
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final settings = await _source.load(uid);
      if (!mounted) return;
      setState(() {
        _saved = settings;
        _doseEnabled = settings.doseEnabled;
        // A stored value that is not one of the choices would break the menu:
        // use the nearest choice.
        _escalationMinutes = NotificationsScreen.escalationChoices.reduce(
          (a, b) =>
              (a - settings.escalationMinutes).abs() <=
                  (b - settings.escalationMinutes).abs()
              ? a
              : b,
        );
        _quietHoursEnabled = settings.quietHoursEnabled;
        _hideNames = settings.hideMedicineNamesOnLockScreen;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  /// What the screen holds now, on top of what was saved (the values that
  /// have no switch here are kept as they were).
  NotificationSettings get _current => _saved!.copyWith(
    doseEnabled: _doseEnabled,
    escalationMinutes: _escalationMinutes,
    quietHoursEnabled: _quietHoursEnabled,
    hideMedicineNamesOnLockScreen: _hideNames,
  );

  bool get _changed {
    final saved = _saved;
    if (saved == null) return false;
    return _doseEnabled != saved.doseEnabled ||
        _escalationMinutes != saved.escalationMinutes ||
        _quietHoursEnabled != saved.quietHoursEnabled ||
        _hideNames != saved.hideMedicineNamesOnLockScreen;
  }

  Future<void> _save() async {
    final uid = _source.uid;
    if (_saving || _saved == null || uid == null || uid.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final settings = _current;

    setState(() => _saving = true);
    try {
      await _source.save(uid, settings);
      _source.apply(settings);
      if (!mounted) return;
      setState(() {
        _saved = settings;
        _saving = false;
        _justSaved = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.snackbarSaved)));
      await Future<void>.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _justSaved = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.accSaveFailed),
            backgroundColor: AppColors.permissionsErrorText,
          ),
        );
    }
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 4,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: SkeletonList(count: 3),
      );
    }
    if (_error != null) {
      return ErrorRetryView(
        message: l10n.couldNotLoadSettings,
        onRetry: _load,
        retryKey: const Key('notif-retry'),
      );
    }

    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.readiness ?? const ReminderReadinessCard(),
                // iOS has no full-screen alarm, so there is nothing to choose.
                if (defaultTargetPlatform == TargetPlatform.android)
                  const AlarmStyleCard(),
                const SharedAlarmsCard(),
                _buildSectionLabel(l10n.sectionAlertTypes),
                const SizedBox(height: 8),
                _buildCard(
                  child: _switchRow(
                    key: const Key('notif-dose-switch'),
                    icon: Icons.notifications_active_rounded,
                    title: l10n.notifDoseTitle,
                    subtitle: l10n.notifDoseSubtitle,
                    value: _doseEnabled,
                    onChanged: (v) => setState(() => _doseEnabled = v),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionLabel(l10n.sectionEscalationTiming),
                const SizedBox(height: 8),
                _buildEscalationCard(l10n),
                const SizedBox(height: 16),
                _buildSectionLabel(l10n.sectionQuietHours),
                const SizedBox(height: 8),
                _buildQuietHoursCard(l10n),
                const SizedBox(height: 12),
                _buildCard(
                  key: const Key('notif-privacy-card'),
                  child: _switchRow(
                    key: const Key('notif-privacy-switch'),
                    title: l10n.notifPrivacyTitle,
                    subtitle: l10n.notifPrivacyBody,
                    value: _hideNames,
                    onChanged: (v) => setState(() => _hideNames = v),
                  ),
                ),
                const SizedBox(height: 12),
                _buildSaveButton(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.surface,
                  size: 20,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).notificationsTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 32,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEscalationCard(AppLocalizations l10n) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.escalationLabel,
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
                decoration: BoxDecoration(
                  color: AppColors.permissionsChipFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    key: const Key('notif-escalation'),
                    value: _escalationMinutes,
                    borderRadius: BorderRadius.circular(8),
                    dropdownColor: AppColors.surface,
                    icon: const Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.reportPrimary,
                      size: 18,
                    ),
                    style: const TextStyle(
                      color: AppColors.reportPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      for (final minutes
                          in NotificationsScreen.escalationChoices)
                        DropdownMenuItem<int>(
                          value: minutes,
                          child: Text(l10n.minutesFormat(minutes)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _escalationMinutes = value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.escalationMinutesDesc,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuietHoursCard(AppLocalizations l10n) {
    final saved = _saved!;
    final range =
        '${TimeOfDay(hour: saved.quietStartHour, minute: saved.quietStartMinute).format(context)}'
        ' – '
        '${TimeOfDay(hour: saved.quietEndHour, minute: saved.quietEndMinute).format(context)}';

    return _buildCard(
      child: _switchRow(
        key: const Key('notif-quiet-switch'),
        title: l10n.quietHoursLabel,
        subtitle: range,
        subtitleKey: const Key('notif-quiet-range'),
        note: l10n.quietHoursDoseNote,
        value: _quietHoursEnabled,
        onChanged: (v) => setState(() => _quietHoursEnabled = v),
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    final active = _changed && !_saving;

    return ElevatedButton(
      key: const Key('notif-save'),
      onPressed: active ? _save : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: _justSaved
            ? AppColors.notificationsSaved
            : AppColors.formAccent,
        foregroundColor: AppColors.surface,
        disabledBackgroundColor: _justSaved
            ? AppColors.notificationsSaved
            : AppColors.permissionsInactiveFill,
        disabledForegroundColor: _justSaved
            ? AppColors.surface
            : AppColors.permissionsSecondary,
        minimumSize: const Size.fromHeight(52),
        elevation: 4,
        shadowColor: AppColors.formAccent.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_saving)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.surface,
              ),
            )
          else
            Icon(
              _justSaved ? Icons.done_all_rounded : Icons.check_circle_rounded,
              size: 20,
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              _justSaved ? l10n.snackbarSavedDone : l10n.btnSavePreferences,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.permissionsSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildCard({Key? key, required Widget child}) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }

  /// A title, a line under it, an optional longer note, and a switch.
  Widget _switchRow({
    required Key key,
    IconData? icon,
    required String title,
    required String subtitle,
    Key? subtitleKey,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.permissionsChipFill,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.reportPrimary),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.reportPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                key: subtitleKey,
                style: const TextStyle(
                  color: AppColors.permissionsSecondary,
                  fontSize: 13,
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: 6),
                Text(
                  note,
                  key: const Key('notif-quiet-dose-note'),
                  style: const TextStyle(
                    color: AppColors.permissionsSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        AppToggleSwitch(
          key: key,
          value: value,
          onChanged: onChanged,
          label: title,
        ),
      ],
    );
  }
}
