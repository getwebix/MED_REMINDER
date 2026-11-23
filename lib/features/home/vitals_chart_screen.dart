import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'add_vitals_entry_data.dart';
import 'add_vitals_entry_screen.dart';
import 'vitals_chart_data.dart';
import 'vitals_chart_parts.dart';
import 'vitals_chart_source.dart';
import 'vitals_data.dart';

/// Home → Vitals → one vital over time: 7 / 30 / 90 / 365 days, a line chart
/// (two lines for blood pressure) over a shaded reference band, the nearest
/// reading when a point is tapped, the latest reading, a plain trend sentence,
/// and a button to log a new reading.
class VitalsChartScreen extends StatefulWidget {
  const VitalsChartScreen({
    super.key,
    required this.userName,
    required this.vitalType,
    this.profileId,
    this.loader,
  });

  final String userName;
  final VitalType vitalType;

  /// The profile to show (null = the profile the app has selected).
  final String? profileId;

  /// Test seam: loads the points (null = Firestore).
  @visibleForTesting
  final VitalsChartLoader? loader;

  @override
  State<VitalsChartScreen> createState() => _VitalsChartScreenState();
}

class _VitalsChartScreenState extends State<VitalsChartScreen> {
  VitalChartRange _range = VitalChartRange.days7;

  /// Points for the selected range: raw readings for 7D / 30D / 90D, one point
  /// per day for 365D.
  List<VitalChartReading> _all = const [];

  VitalsChartState _state = VitalsChartState.loading;
  VitalChartReading? _selected;

  String? get _memberId {
    final given = widget.profileId;
    if (given != null && given.isNotEmpty) return given;
    return ProfileController.instance.memberId;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final memberId = _memberId;
    if (memberId == null || memberId.isEmpty) {
      setState(() => _state = VitalsChartState.noProfile);
      return;
    }

    final range = _range;
    setState(() => _state = VitalsChartState.loading);

    try {
      final load = widget.loader ?? loadVitalsChartFromFirestore;
      final points = await load(
        memberId,
        VitalsData.kindOf(widget.vitalType),
        range,
      );

      // The person may have switched range while this was loading.
      if (!mounted || range != _range) return;
      setState(() {
        _all = points;
        _selected = null;
        _state = VitalsChartState.ready;
      });
    } catch (e) {
      debugPrint('Vitals chart: could not load readings — $e');
      if (!mounted || range != _range) return;
      setState(() {
        _all = const [];
        _state = VitalsChartState.failed;
      });
    }
  }

  List<VitalChartReading> get _readings =>
      VitalsChartData.filteredHistory(_all, _range);

  void _onRange(VitalChartRange range) {
    if (range == _range) return;
    setState(() {
      _range = range;
      _selected = null;
    });
    _load();
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  Future<void> _logNewReading() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddVitalsEntryScreen(
          userName: widget.userName,
          initialType: _addVitalType,
        ),
      ),
    );
    if (!mounted || result == null) return;

    _load();
    final saved = AppLocalizations.of(context).vitalsChartSaved;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(saved)));
  }

  AddVitalType get _addVitalType {
    switch (widget.vitalType) {
      case VitalType.bloodPressure:
        return AddVitalType.bloodPressure;
      case VitalType.bloodGlucose:
        return AddVitalType.glucose;
      case VitalType.weight:
        return AddVitalType.weight;
      case VitalType.heartRate:
        return AddVitalType.heartRate;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final l10n = AppLocalizations.of(context);
    final readings = _readings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          VitalsChartHeader(type: widget.vitalType),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VitalsRangeSelector(
                        selected: _range,
                        onSelected: _onRange,
                      ),
                      const SizedBox(height: 14),
                      VitalsChartCard(
                        type: widget.vitalType,
                        state: _state,
                        readings: readings,
                        selected: _selected,
                        onSelected: (r) => setState(() => _selected = r),
                        onRetry: _load,
                      ),
                      const SizedBox(height: 14),
                      VitalsLatestCard(
                        type: widget.vitalType,
                        latest: VitalsChartData.latest(readings),
                      ),
                      const SizedBox(height: 14),
                      VitalsTrendCard(
                        type: widget.vitalType,
                        readings: readings,
                        range: _range,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          key: const Key('vitals-chart-log'),
                          onPressed: _logNewReading,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                            foregroundColor: AppColors.formAccent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 19,
                          ),
                          label: Text(
                            l10n.vitalsChartLogNew,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextButton.icon(
                        key: const Key('vitals-chart-back'),
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: Text(
                          l10n.vitalsChartBack,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.formAccent,
                        ),
                      ),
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
