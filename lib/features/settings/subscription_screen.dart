import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/constants/app_colors.dart';
import '../../core/subscription/subscription_repository.dart';
import '../../core/subscription/subscription_service.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'compare_plans_screen.dart';
import 'subscription_source.dart';

/// Settings → Subscription: the plan the person really has, when it renews or
/// ends, restoring earlier purchases, and the way to manage or cancel it in
/// the store (a subscription can only be cancelled there).
///
/// While the plan is being read a skeleton shows; if it cannot be read the
/// screen says so and offers Try again, it never shows the free plan to
/// someone who may be paying.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key, this.source});

  /// Where the data comes from (null = the real one).
  final SubscriptionSource? source;

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  late final SubscriptionSource _source =
      widget.source ?? const FirebaseSubscriptionSource();

  SubscriptionInfo? _info;
  bool _loading = true;
  Object? _error;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String? get _uid {
    final id = _source.uid;
    return (id == null || id.isEmpty) ? null : id;
  }

  Future<void> _load() async {
    final uid = _uid;
    if (uid == null) {
      setState(() {
        _info = null;
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final info = await _source.load(uid);
      if (!mounted) return;
      setState(() {
        _info = info;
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _restore() async {
    final uid = _uid;
    if (uid == null || _restoring) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _restoring = true);
    try {
      await _source.restore(uid);
      final info = await _source.load(uid);
      if (!mounted) return;
      setState(() => _info = info);
      _showMessage(
        info?.hasPremiumAccess ?? false
            ? l10n.subRestored
            : l10n.subRestoreNone,
      );
    } on SubscriptionUnavailableException {
      if (mounted) _showMessage(l10n.subUnavailable);
    } catch (_) {
      if (mounted) _showMessage(l10n.subRestoreFailed);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _manageInStore() async {
    final uid = _uid;
    if (uid == null) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          l10n.subManageTitle,
          style: const TextStyle(
            color: AppColors.permissionsHeader,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.subManageBody,
          style: const TextStyle(color: AppColors.shareSecondaryText),
        ),
        actions: [
          TextButton(
            key: const Key('subscription-manage-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: AppColors.shareSecondaryText),
            ),
          ),
          TextButton(
            key: const Key('subscription-manage-open'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.subOpenStore,
              style: const TextStyle(
                color: AppColors.formAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _source.openStore(uid);
    } catch (_) {
      if (mounted) _showMessage(l10n.subManageFailed);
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
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: SkeletonList(count: 2),
      );
    }
    if (_error != null) {
      return ErrorRetryView(
        error: _error,
        onRetry: _load,
        retryKey: const Key('subscription-retry'),
      );
    }

    final l10n = AppLocalizations.of(context);
    final uid = _uid;
    final isPro = _info?.hasPremiumAccess ?? false;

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
                _buildPlanCard(),
                if (uid != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: const Key('subscription-restore'),
                    onPressed: _restoring ? null : _restore,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(l10n.subRestore, textAlign: TextAlign.center),
                  ),
                  if (isPro) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      key: const Key('subscription-manage'),
                      onPressed: _manageInStore,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.interactionWarningRed,
                      ),
                      child: Text(l10n.subManage, textAlign: TextAlign.center),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                _buildCompareButton(),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.subFooter,
                    key: const Key('subscription-footer'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.shareSecondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ),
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
                  AppLocalizations.of(context).settingsSubscription,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 36,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _planName(AppLocalizations l10n, SubscriptionInfo? info) {
    if (info == null) return l10n.subPlanFree;
    return switch (info.plan) {
      SubscriptionPlan.free => l10n.subPlanFree,
      SubscriptionPlan.monthlyPremium =>
        '${l10n.upgradePlanSoloName} · ${l10n.upgradeMonthly}',
      SubscriptionPlan.annualPremium =>
        '${l10n.upgradePlanSoloName} · ${l10n.upgradeAnnual}',
      SubscriptionPlan.familyPlan => l10n.upgradePlanFamilyName,
    };
  }

  String _statusText(AppLocalizations l10n, SubscriptionInfo? info) {
    if (info == null || info.plan == SubscriptionPlan.free) {
      return l10n.subStatusNone;
    }
    return switch (info.status) {
      SubscriptionStatus.active => l10n.subStatusActive,
      SubscriptionStatus.trial => l10n.subStatusTrial,
      SubscriptionStatus.canceled => l10n.subStatusCanceled,
      SubscriptionStatus.expired => l10n.subStatusExpired,
      SubscriptionStatus.gracePeriod => l10n.subStatusGrace,
    };
  }

  /// The date row: (label, date), or null when there is nothing to say.
  (String, DateTime)? _dateRow(AppLocalizations l10n, SubscriptionInfo? info) {
    final end = info?.expiresAt;
    if (info == null || info.plan == SubscriptionPlan.free || end == null) {
      return null;
    }
    return switch (info.status) {
      SubscriptionStatus.expired => (l10n.subExpiredOn, end),
      SubscriptionStatus.canceled => (l10n.subAccessUntil, end),
      _ => (info.willRenew ? l10n.subRenewsOn : l10n.subAccessUntil, end),
    };
  }

  Widget _buildPlanCard() {
    final l10n = AppLocalizations.of(context);
    final info = _info;
    final isPro = info?.hasPremiumAccess ?? false;
    final row = _dateRow(l10n, info);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.shareBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.permissionsCardShadow,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.permissionsHeader,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  size: 28,
                  color: AppColors.subscriptionGold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _planName(l10n, info),
                      key: const Key('subscription-plan'),
                      style: const TextStyle(
                        color: AppColors.permissionsHeader,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusText(l10n, info),
                      key: const Key('subscription-status'),
                      style: const TextStyle(
                        color: AppColors.shareSecondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isPro) ...[
                const SizedBox(width: 8),
                Container(
                  key: const Key('subscription-pro-badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.permissionsHeader,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.settingsPro,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (row != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(
                height: 1,
                thickness: 1,
                color: AppColors.shareDivider,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    row.$1,
                    style: const TextStyle(
                      color: AppColors.shareSecondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormat.yMMMd(l10n.localeName).format(row.$2),
                  key: const Key('subscription-date'),
                  style: const TextStyle(
                    color: AppColors.permissionsHeader,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompareButton() {
    return ElevatedButton(
      key: const Key('subscription-compare'),
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ComparePlansScreen())),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.formAccent,
        foregroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(56),
        elevation: 4,
        shadowColor: AppColors.formAccent.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              AppLocalizations.of(context).upgradeCompareAll,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }
}
