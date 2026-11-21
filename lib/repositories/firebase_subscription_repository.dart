/// ============================================================
/// FIREBASE SUBSCRIPTION REPOSITORY — M12 RevenueCat Integration
/// ============================================================
///
/// Implements SubscriptionRepository using:
///   - Firestore reads for subscription state (customers/{uid})
///   - RevenueCat SDK for purchases/restores
///
/// Spark-compatible: client-side only, no Cloud Functions.
/// RevenueCat handles server-side sync via webhooks.
/// ============================================================

library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/subscription/subscription_repository.dart';
import '../core/subscription/subscription_service.dart';

class FirebaseSubscriptionRepository implements SubscriptionRepository {
  // Singleton
  static final FirebaseSubscriptionRepository instance =
      FirebaseSubscriptionRepository._();
  FirebaseSubscriptionRepository._();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  /// The subscription of [uid] (null = no record: the free plan). A failed
  /// read is NOT turned into null here: it throws, so a screen can say "could
  /// not load" instead of showing a paying person the free plan.
  Future<SubscriptionInfo?> loadSubscription(String uid) async {
    final doc = await _firestore.collection('customers').doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return SubscriptionInfo(
      uid: uid,
      plan: SubscriptionPlanX.fromString(data['activePlan'] as String?),
      status: SubscriptionStatusX.fromString(data['status'] as String?),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
      renewalEnabled: data['renewalEnabled'] as bool? ?? false,
      revenueCatId: data['revenueCatId'] as String?,
    );
  }

  /// Like [loadSubscription], but a failed read gives null (for the places
  /// that only ask "does this person have Pro", where failing closed is right).
  @override
  Future<SubscriptionInfo?> getSubscription(String uid) async {
    try {
      return await loadSubscription(uid);
    } catch (e) {
      debugPrint('FirebaseSubscriptionRepository: getSubscription failed: $e');
      return null;
    }
  }

  /// Watch subscription state in realtime.
  /// Streams from Firestore customers/{uid} collection.
  @override
  Stream<SubscriptionInfo?> watchSubscription(String uid) {
    return _firestore.collection('customers').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      return SubscriptionInfo(
        uid: uid,
        plan: SubscriptionPlanX.fromString(data['activePlan'] as String?),
        status: SubscriptionStatusX.fromString(data['status'] as String?),
        startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
        expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
        renewalEnabled: data['renewalEnabled'] as bool? ?? false,
        revenueCatId: data['revenueCatId'] as String?,
      );
    });
  }

  /// Subscribe to a plan (initiates purchase flow via RevenueCat).
  @override
  Future<void> subscribe({
    required String uid,
    required SubscriptionPlan plan,
  }) async {
    try {
      // Get offerings from RevenueCat
      final offerings = await SubscriptionService.instance.getOfferings();
      final package = _findPackageForPlan(offerings, plan);
      if (package == null) {
        throw const PlanNotOfferedException();
      }

      // Initiate purchase flow via RevenueCat
      await SubscriptionService.instance.purchasePackage(package);

      // RevenueCat webhook will sync to Firestore automatically
      debugPrint('M12: Purchase initiated for $plan');
    } on PlatformException catch (e) {
      // Closing the store's purchase sheet is not an error.
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        throw const PurchaseCancelledException();
      }
      debugPrint('M12: subscribe failed: $e');
      rethrow;
    } catch (e) {
      debugPrint('M12: subscribe failed: $e');
      rethrow;
    }
  }

  /// The store's own price text for each plan that can be bought now (for
  /// example "$6.99"). A plan the store does not offer, or no purchases set
  /// up, is simply missing: the screen then shows no price rather than a
  /// made-up one.
  Future<Map<SubscriptionPlan, String>> loadPrices() async {
    try {
      final offerings = await SubscriptionService.instance.getOfferings();
      final prices = <SubscriptionPlan, String>{};
      for (final plan in const [
        SubscriptionPlan.monthlyPremium,
        SubscriptionPlan.annualPremium,
        SubscriptionPlan.familyPlan,
      ]) {
        final package = _findPackageForPlan(offerings, plan);
        if (package != null) {
          prices[plan] = package.storeProduct.priceString;
        }
      }
      return prices;
    } catch (e) {
      debugPrint('FirebaseSubscriptionRepository: loadPrices failed: $e');
      return const {};
    }
  }

  /// Cancel active subscription.
  ///
  /// Subscriptions can only be cancelled in the store, not from the SDK, and
  /// `customers/{uid}` is server-write-only (firestore.rules), so this opens
  /// the store's subscription management page. The status in Firestore will
  /// update when the server (RevenueCat webhook) syncs it.
  /// Subscription remains active until expiresAt.
  @override
  Future<void> cancelSubscription(String uid) async {
    final uri = Uri.parse(
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'https://apps.apple.com/account/subscriptions'
          : 'https://play.google.com/store/account/subscriptions',
    );
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        throw Exception('Could not open subscription management page');
      }
    } catch (e) {
      debugPrint('M12: cancelSubscription failed: $e');
      rethrow;
    }
  }

  /// Restore previous purchases (e.g., after app reinstall).
  @override
  Future<SubscriptionInfo?> restorePurchases(String uid) async {
    try {
      await SubscriptionService.instance.restorePurchases();
      // RevenueCat webhook will sync to Firestore
      // Return updated subscription from Firestore
      return await getSubscription(uid);
    } on SubscriptionUnavailableException {
      // Let the UI say purchases are unavailable instead of "none found".
      rethrow;
    } catch (e) {
      debugPrint('M12: restorePurchases failed: $e');
      return null;
    }
  }

  /// Check if user has premium access right now.
  @override
  Future<bool> hasPremiumAccess(String uid) async {
    try {
      final sub = await getSubscription(uid);
      return sub?.hasPremiumAccess ?? false;
    } catch (e) {
      debugPrint('M12: hasPremiumAccess failed: $e');
      return false;
    }
  }

  /// Helper: find the RevenueCat package for a given plan.
  Package? _findPackageForPlan(Offerings offerings, SubscriptionPlan plan) {
    final currentOffering = offerings.current;
    if (currentOffering == null) return null;

    switch (plan) {
      case SubscriptionPlan.free:
        return null; // Free plan doesn't need purchase
      case SubscriptionPlan.monthlyPremium:
        return currentOffering.monthly;
      case SubscriptionPlan.annualPremium:
        return currentOffering.annual;
      case SubscriptionPlan.familyPlan:
        // Only a package named for the family plan: never "the first one",
        // which would sell a different plan than the one chosen.
        for (final p in currentOffering.availablePackages) {
          if (p.identifier.contains('family')) return p;
        }
        return null;
    }
  }
}
