import '../../core/subscription/subscription_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/firebase_subscription_repository.dart';

/// Where the Subscription screen gets its data and sends its actions. The
/// real one talks to Firestore and the store; tests use a fake.
abstract class SubscriptionSource {
  /// The signed-in person (null or empty: nobody).
  String? get uid;

  /// The subscription of [uid]; null means there is none (the free plan). A
  /// failed read throws.
  Future<SubscriptionInfo?> load(String uid);

  /// Asks the store for the earlier purchases. Throws
  /// `SubscriptionUnavailableException` when purchases are not set up.
  Future<void> restore(String uid);

  /// Opens the store's page where a subscription is managed or cancelled.
  Future<void> openStore(String uid);
}

/// The real source.
class FirebaseSubscriptionSource implements SubscriptionSource {
  const FirebaseSubscriptionSource();

  FirebaseSubscriptionRepository get _repo =>
      FirebaseSubscriptionRepository.instance;

  @override
  String? get uid => AuthRepository.instance.currentUid;

  @override
  Future<SubscriptionInfo?> load(String uid) => _repo.loadSubscription(uid);

  @override
  Future<void> restore(String uid) => _repo.restorePurchases(uid);

  @override
  Future<void> openStore(String uid) => _repo.cancelSubscription(uid);
}
