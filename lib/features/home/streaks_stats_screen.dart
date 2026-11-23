import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_error_text.dart';
import '../../core/constants/app_colors.dart';
import '../../core/home_day.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/streak_calculator.dart';
import '../../core/streak_history.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../models/dose.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'home_dose_source.dart';
import 'streaks_stats_data.dart';
import 'streaks_stats_parts.dart';

/// Home → Streaks & Stats: how consistently the person takes their medicine.
///
/// The current and best streak, this month's adherence, a 30 / 90 day trend
/// and the achievements earned, all worked out from the profile's real doses.
/// The past 89 days come from the shared [StreakHistory] (read once per
/// profile and day, the same cache Home uses); today's doses are a small read.
class StreaksStatsScreen extends StatefulWidget {
  const StreaksStatsScreen({
    super.key,
    this.userName,
    this.profileId,
    this.doseSource,
    this.share,
  });

  /// The name shown in the encouragement line (null or empty: no name).
  final String? userName;

  /// The profile to show. Home passes the one it is showing, so both screens
  /// always agree; null = the profile the app has selected.
  final String? profileId;

  /// Test seam (null = Firestore).
  @visibleForTesting
  final HomeDoseSource? doseSource;

  /// Test seam: opens the share sheet with a text (null = the real one).
  @visibleForTesting
  final Future<void> Function(String text)? share;

  @override
  State<StreaksStatsScreen> createState() => _StreaksStatsScreenState();
}

class _StreaksStatsScreenState extends State<StreaksStatsScreen> {
  StreakTrendRange _range = StreakTrendRange.thirtyDays;

  bool _loading = true;

  /// What went wrong (null = nothing); [_noProfile] when none was selected.
  Object? _error;
  bool _noProfile = false;

  List<Dose> _doses = const [];
  tz.Location? _zone;
  StreakResult? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profileId = widget.profileId?.isNotEmpty == true
        ? widget.profileId
        : ProfileController.instance.memberId;
    if (profileId == null || profileId.isEmpty) {
      setState(() {
        _noProfile = true;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _noProfile = false;
    });

    try {
      final source = widget.doseSource ?? HomeDoseSource.firestore();
      final zone = await source.zoneOf(profileId);
      final history = StreakHistoryRegistry.instance.forProfile(
        profileId,
        zone,
        (start, end) => source.getDosesBetween(profileId, start, end),
      );
      final day = HomeDay.of(zone);
      final today = await source.getDosesBetween(
        profileId,
        day.startUtc,
        day.endUtc,
      );
      final result = await history.result(today);
      if (!mounted) return;
      setState(() {
        _zone = zone;
        _result = result;
        _doses = [...history.past, ...today];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  StreakStatsSummary? get _summary {
    final result = _result;
    if (result == null) return null;
    return StreaksStatsData.summary(
      result: result,
      monthAdherencePercent: StreakCalculator.monthAdherencePercent(
        result,
        now: DateTime.now(),
        zone: _zone,
      ),
    );
  }

  Future<void> _shareStats() async {
    final summary = _summary;
    if (summary == null) return;
    final l10n = AppLocalizations.of(context);
    final text = l10n.streaksShareText(
      l10n.streaksDaysCount(summary.currentStreak),
      l10n.streaksDaysCount(summary.longestStreak),
      summary.monthAdherencePercent,
    );
    final messenger = ScaffoldMessenger.of(context);
    final failed = l10n.streaksShareFailed;
    try {
      await (widget.share ??
          (t) async {
            await SharePlus.instance.share(ShareParams(text: t));
          })(text);
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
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
    final summary = _summary;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StreaksHeader(
            userName: widget.userName,
            currentStreak: summary?.currentStreak ?? 0,
            onShare: _shareStats,
            canShare: summary != null,
          ),
          Expanded(child: _buildBody(summary)),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: _onBottomNavigationTap,
      ),
    );
  }

  Widget _buildBody(StreakStatsSummary? summary) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_noProfile || _error != null || summary == null) {
      final error = _error;
      final message = error == null
          ? l10n.streaksNoProfile
          : AppErrorText.of(l10n, error);
      final canRetry = error != null && AppErrorText.canRetry(error);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: AppColors.calendarMissed,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                key: const Key('streaks-error'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              if (canRetry) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  key: const Key('streaks-retry'),
                  onPressed: _load,
                  child: Text(l10n.appErrorRetry),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final points = StreaksStatsData.trend(
      doses: _doses,
      zone: _zone,
      range: _range,
      now: DateTime.now(),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
          child: Column(
            children: [
              CurrentStreakCard(summary: summary),
              const SizedBox(height: 12),
              StreaksMiniStats(summary: summary),
              const SizedBox(height: 12),
              StreaksTrendCard(
                points: points,
                range: _range,
                onRange: (r) => setState(() => _range = r),
              ),
              const SizedBox(height: 12),
              StreaksAchievementsCard(achievements: summary.achievements),
            ],
          ),
        ),
      ),
    );
  }
}
