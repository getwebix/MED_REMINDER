import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/subscription/subscription_repository.dart';
import '../../core/subscription/subscription_service.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/firebase_subscription_repository.dart';
import '../../widgets/app_avatar.dart';
import 'compare_plans_screen.dart';
import 'payment_success_screen.dart';
import 'upgrade_data.dart';

/// The plans a person can buy: choose Solo or Family, monthly or annual (for
/// Solo), and continue to the store's own purchase sheet.
///
/// Prices are the store's: they are shown only when the store has been asked
/// and answered, never invented, and the store's sheet shows the exact price
/// and any free trial before the person confirms.
class UpgradeScreen extends StatefulWidget {
  const UpgradeScreen({
    super.key,
    this.initialPlanId,
    this.uidProvider,
    this.onSubscribe,
    this.onRestore,
    this.loadPrices,
  });

  /// The plan to start on ('solo' or 'family'), from Compare plans.
  final String? initialPlanId;

  /// For tests: the signed-in person (null = the real one).
  @visibleForTesting
  final String? Function()? uidProvider;

  /// For tests: replaces the real purchase.
  @visibleForTesting
  final Future<void> Function(String uid, SubscriptionPlan plan)? onSubscribe;

  /// For tests: replaces the real restore.
  @visibleForTesting
  final Future<SubscriptionInfo?> Function(String uid)? onRestore;

  /// For tests: the store's prices (null = ask the real store).
  @visibleForTesting
  final Future<Map<SubscriptionPlan, String>> Function()? loadPrices;

  @override
  State<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends State<UpgradeScreen> {
  bool _isAnnual = true;
  late String _selectedPlan;
  Map<SubscriptionPlan, String> _prices = const {};
  bool _buying = false;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    _selectedPlan = UpgradeData.planIds.contains(widget.initialPlanId)
        ? widget.initialPlanId!
        : UpgradeData.defaultPlanId;
    _readPrices();
  }

  Future<void> _readPrices() async {
    try {
      final prices =
          await (widget.loadPrices ??
              FirebaseSubscriptionRepository.instance.loadPrices)();
      if (mounted) setState(() => _prices = prices);
    } catch (_) {
      // No prices: none are shown.
    }
  }

  String? get _uid {
    final id =
        (widget.uidProvider ?? () => AuthRepository.instance.currentUid)();
    return (id == null || id.isEmpty) ? null : id;
  }

  /// The plan that will be bought for the choice on screen.
  SubscriptionPlan get _plan {
    if (_selectedPlan == 'family') return SubscriptionPlan.familyPlan;
    return _isAnnual
        ? SubscriptionPlan.annualPremium
        : SubscriptionPlan.monthlyPremium;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onRestore() async {
    final l10n = AppLocalizations.of(context);
    final uid = _uid;
    if (uid == null) {
      _showMessage(l10n.upgradeSignInFirst);
      return;
    }
    if (_restoring) return;
    setState(() => _restoring = true);
    try {
      final info =
          await (widget.onRestore ??
              FirebaseSubscriptionRepository.instance.restorePurchases)(uid);
      if (!mounted) return;
      _showMessage(
        info != null && info.hasPremiumAccess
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

  Future<void> _onSubscribe() async {
    final l10n = AppLocalizations.of(context);
    final uid = _uid;
    if (uid == null) {
      _showMessage(l10n.upgradeSignInFirst);
      return;
    }
    if (_buying) return;

    final planId = _selectedPlan;
    final annual = _isAnnual;
    setState(() => _buying = true);
    try {
      await (widget.onSubscribe ??
          (u, p) => FirebaseSubscriptionRepository.instance.subscribe(
            uid: u,
            plan: p,
          ))(uid, _plan);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              PaymentSuccessScreen(planId: planId, isAnnual: annual),
        ),
      );
    } on PurchaseCancelledException {
      // The person closed the store's sheet: nothing to say.
    } on PlanNotOfferedException {
      if (mounted) _showMessage(l10n.upgradePlanUnavailable);
    } on SubscriptionUnavailableException {
      if (mounted) _showMessage(l10n.subUnavailable);
    } catch (_) {
      if (mounted) _showMessage(l10n.upgradePurchaseFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  void _openComparison() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ComparePlansScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(l10n),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroCard(l10n),
                        const SizedBox(height: 16),
                        _buildUnlockCard(l10n),
                        const SizedBox(height: 16),
                        _buildSectionHeader(l10n),
                        const SizedBox(height: 12),
                        _buildBillingToggle(l10n),
                        const SizedBox(height: 12),
                        for (final id in UpgradeData.planIds) ...[
                          _buildPlanCard(l10n, id),
                          if (id != UpgradeData.planIds.last)
                            const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 20),
                        _buildCta(l10n),
                        const SizedBox(height: 8),
                        Text(
                          l10n.upgradePriceNote,
                          key: const Key('upgrade-price-note'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.permissionsSecondary,
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSecondaryLinks(l10n),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            l10n.subFooter,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.permissionsSecondary,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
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
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  l10n.upgradeTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

  Widget _buildHeroCard(AppLocalizations l10n) {
    return _card(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.reportPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 26,
              color: AppColors.subscriptionGold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.upgradeHeroTitle,
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.upgradeHeroSubtitle,
                  style: const TextStyle(
                    color: AppColors.permissionsSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockCard(AppLocalizations l10n) {
    final ids = UpgradeData.unlockIds;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.upgradeUnlockHeader.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < ids.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildUnlockRow(l10n, ids[i]),
                ],
              ],
            ),
          ),
          InkWell(
            key: const Key('upgrade-see-comparison'),
            onTap: _openComparison,
            child: Container(
              color: AppColors.permissionsChipFill,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.upgradeSeeComparison,
                      style: const TextStyle(
                        color: AppColors.formAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.formAccent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockRow(AppLocalizations l10n, String id) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 18,
          color: AppColors.formAccent,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            switch (id) {
              'interactions' => l10n.upgradeUnlockInteractions,
              'refills' => l10n.upgradeUnlockRefills,
              'reports' => l10n.upgradeUnlockReports,
              _ => l10n.upgradeUnlockFamily,
            },
            style: const TextStyle(
              color: AppColors.reportPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(AppLocalizations l10n) {
    return Text(
      l10n.upgradeChoosePlan.toUpperCase(),
      style: const TextStyle(
        color: AppColors.reportPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildBillingToggle(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: AppColors.permissionsCardShadow,
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildBillingOption(
            key: const Key('upgrade-monthly'),
            label: l10n.upgradeMonthly,
            selected: !_isAnnual,
            onTap: () => setState(() => _isAnnual = false),
          ),
          _buildBillingOption(
            key: const Key('upgrade-annual'),
            label: l10n.upgradeAnnual,
            selected: _isAnnual,
            onTap: () => setState(() => _isAnnual = true),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingOption({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.reportPrimary : AppColors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? AppColors.surface
                  : AppColors.permissionsSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(AppLocalizations l10n, String id) {
    final selected = _selectedPlan == id;
    final price = _price(l10n, id);

    return GestureDetector(
      key: Key('upgrade-plan-$id'),
      onTap: () => setState(() => _selectedPlan = id),
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        selected: selected,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.formAccent : AppColors.transparent,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.permissionsCardShadow,
                blurRadius: 20,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildRadio(selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      id == 'solo'
                          ? l10n.upgradePlanSoloName
                          : l10n.upgradePlanFamilyName,
                      style: const TextStyle(
                        color: AppColors.reportPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      id == 'solo'
                          ? l10n.upgradePlanSoloSubtitle
                          : l10n.upgradePlanFamilySubtitle,
                      style: const TextStyle(
                        color: AppColors.permissionsSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (price != null) ...[
                const SizedBox(width: 8),
                Text(
                  price,
                  key: Key('upgrade-price-$id'),
                  style: const TextStyle(
                    color: AppColors.reportPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadio(bool selected) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected
            ? AppColors.formAccent
            : AppColors.permissionsInactiveFill,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : AppColors.transparent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  /// The store's price for the plan this card would buy (null = the store has
  /// not given one: nothing is shown).
  String? _price(AppLocalizations l10n, String id) {
    if (id == 'family') return _prices[SubscriptionPlan.familyPlan];
    if (_isAnnual) {
      final value = _prices[SubscriptionPlan.annualPremium];
      return value == null ? null : l10n.upgradePriceAnnual(value);
    }
    final value = _prices[SubscriptionPlan.monthlyPremium];
    return value == null ? null : l10n.upgradePriceMonthly(value);
  }

  Widget _buildCta(AppLocalizations l10n) {
    return ElevatedButton(
      key: const Key('upgrade-subscribe'),
      onPressed: _buying ? null : _onSubscribe,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.formAccent,
        foregroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(56),
        elevation: 6,
        shadowColor: AppColors.reportGenerateShadow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_buying)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.surface,
              ),
            )
          else
            const Icon(
              Icons.verified_rounded,
              size: 20,
              color: AppColors.subscriptionGold,
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              l10n.upgradeContinue,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryLinks(AppLocalizations l10n) {
    return Column(
      children: [
        TextButton(
          key: const Key('upgrade-compare'),
          onPressed: _openComparison,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(
            l10n.upgradeCompareAll,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.formAccent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          key: const Key('upgrade-restore'),
          onPressed: _restoring ? null : _onRestore,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(
            l10n.upgradeRestorePurchase,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: AppColors.permissionsCardShadow,
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: child,
    );
  }
}
