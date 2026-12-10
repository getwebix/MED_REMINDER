import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/services/health_plugin_source.dart';
import '../../core/services/health_sync_service.dart';
import '../../core/vitals/vital_models.dart';
import '../../core/vitals/vital_types.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../repositories/firebase_vitals_repository.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../settings/subscription_screen.dart';
import 'add_vitals_entry_screen.dart';
import 'vitals_chart_screen.dart';
import 'vitals_data.dart';
import 'vitals_list_parts.dart';
import '../../core/profile/profile_access.dart';

/// Loads the newest readings of every vital of a profile (the default reads
/// Firestore; widget tests pass a fake).
typedef VitalsListLoader = Future<Map<VitalKind, List<VitalReading>>> Function(
  String memberId,
);

Future<Map<VitalKind, List<VitalReading>>> loadVitalsListFromFirestore(
  String memberId,
) async {
  final repo = FirebaseVitalsRepository.instance;
  const kinds = VitalKind.values;
  final results = await Future.wait([
    for (final kind in kinds)
      repo.list(memberId, kind, limit: VitalsData.sparklineReadings),
  ]);
  return {for (var i = 0; i < kinds.length; i++) kinds[i]: results[i]};
}

/// Home → Vitals: one card per vital that has readings (newest value, trend,
/// a small line of recent values), the "+" to log one, a card to import from
/// Health Connect / Apple Health, and a tap on a card for its chart.
class VitalsListScreen extends StatefulWidget {
  const VitalsListScreen({
    super.key,
    required this.userName,
    this.profileImagePath,
    this.profileId,
    this.loader,
    this.healthSync,
  });

  final String userName;
  final String? profileImagePath;

  /// The profile to show (null = the profile the app has selected).
  final String? profileId;

  /// Test seam: loads the readings (null = Firestore).
  @visibleForTesting
  final VitalsListLoader? loader;

  /// Test seam: the health import (null = the real one).
  @visibleForTesting
  final HealthSyncService? healthSync;

  @override
  State<VitalsListScreen> createState() => _VitalsListScreenState();
}

class _VitalsListScreenState extends State<VitalsListScreen> {
  List<VitalMetric> _metrics = const [];

  bool _loading = true;
  bool _loadFailed = false;
  bool _noProfile = false;

  late final HealthSyncService _healthSync =
      widget.healthSync ?? buildHealthSyncService();
  bool _syncing = false;
  DateTime? _lastSyncAt;

  static String get _healthAppName =>
      Platform.isIOS ? 'Apple Health' : 'Health Connect';

  String? get _memberId {
    final given = widget.profileId;
    if (given != null && given.isNotEmpty) return given;
    return ProfileController.instance.memberId;
  }

  @override
  void initState() {
    super.initState();
    _load();
    _loadLastSync();
  }

  Future<void> _loadLastSync() async {
    final memberId = _memberId;
    if (memberId == null || memberId.isEmpty) return;
    final at = await PrefsHealthSyncStateStore().lastSync(memberId);
    if (mounted) setState(() => _lastSyncAt = at);
  }

  Future<void> _syncHealth() async {
    if (_syncing) return;
    final memberId = _memberId;
    final l10n = AppLocalizations.of(context);
    if (memberId == null || memberId.isEmpty) {
      _snack(l10n.vitalsErrNoProfile);
      return;
    }

    setState(() => _syncing = true);
    final report = await _healthSync.syncNow(memberId);
    if (!mounted) return;
    setState(() => _syncing = false);

    switch (report.outcome) {
      case HealthSyncOutcome.success:
        _snack(
          report.imported > 0
              ? l10n.healthSyncDone(report.imported)
              : l10n.healthSyncNothingNew,
        );
        _loadLastSync();
        if (report.imported > 0) _load();
      case HealthSyncOutcome.notPro:
        _showProDialog();
      case HealthSyncOutcome.permissionDenied:
        _snack(l10n.healthSyncDenied(_healthAppName));
      case HealthSyncOutcome.unavailable:
        _snack(l10n.healthSyncUnavailable(_healthAppName));
      case HealthSyncOutcome.failed:
        _snack(l10n.healthSyncFailed);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _showProDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.healthSyncProOnly),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
            child: Text(l10n.healthSyncSeePlans),
          ),
        ],
      ),
    );
  }

  /// Loads each vital's most recent readings for the selected profile.
  Future<void> _load() async {
    final memberId = _memberId;
    if (memberId == null || memberId.isEmpty) {
      setState(() {
        _noProfile = true;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _loadFailed = false;
      _noProfile = false;
    });

    try {
      final load = widget.loader ?? loadVitalsListFromFirestore;
      final readings = await load(memberId);
      if (!mounted) return;
      setState(() {
        _metrics = VitalsData.fromReadings(readings);
        _loading = false;
      });
    } catch (e) {
      debugPrint('Vitals list: could not load readings — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  Future<void> _openVitalChart(VitalMetric metric) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VitalsChartScreen(
          userName: widget.userName,
          vitalType: metric.type,
        ),
      ),
    );
    // A reading may have been logged from the chart screen.
    if (mounted) _load();
  }

  Future<void> _addVitalEntry() async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddVitalsEntryScreen(userName: widget.userName),
      ),
    );
    if (!mounted || result == null) return;

    _load();
    _snack(AppLocalizations.of(context).vitalsChartSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          VitalsListHeader(profileImagePath: widget.profileImagePath),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VitalsProfileRow(name: widget.userName),
                      const SizedBox(height: 14),
                      VitalsSummaryCard(
                        metrics: _metrics,
                        onAdd: _addVitalEntry,
                      ),
                      const SizedBox(height: 10),
                      VitalsHealthSyncCard(
                        appName: _healthAppName,
                        lastSync: _lastSyncAt,
                        syncing: _syncing,
                        onSync: _syncHealth,
                      ),
                      const SizedBox(height: 10),
                      if (_metrics.isNotEmpty) ...[
                        VitalsLoggedTodayBar(metrics: _metrics),
                        const SizedBox(height: 12),
                      ],
                      if (_loading && _metrics.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.formAccent,
                            ),
                          ),
                        ),
                      if (!_loading && _noProfile)
                        VitalsInfoCard(
                          text: l10n.vitalsErrNoProfile,
                          messageKey: const Key('vitals-no-profile'),
                        ),
                      if (!_loading && _loadFailed)
                        VitalsInfoCard(
                          text: l10n.vitalsLoadFailed,
                          messageKey: const Key('vitals-error'),
                          onRetry: _load,
                        ),
                      if (!_loading &&
                          !_loadFailed &&
                          !_noProfile &&
                          _metrics.isEmpty)
                        VitalsInfoCard(
                          text: l10n.vitalsNoReadings,
                          messageKey: const Key('vitals-empty'),
                        ),
                      for (final metric in _metrics)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: VitalMetricCard(
                            metric: metric,
                            onTap: () => _openVitalChart(metric),
                          ),
                        ),
                      if (_metrics.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        const VitalsHintBar(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: _onBottomNavigationTap,
      ),
    );
  }
}
