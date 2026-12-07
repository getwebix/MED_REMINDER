import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/subscription/subscription_service.dart';
import 'package:med_remind_app/repositories/firebase_subscription_repository.dart';

void main() {
  test('a restore that cannot run is not reported as "nothing found"', () {
    // No store key in tests, so purchases are not set up.
    expect(
      FirebaseSubscriptionRepository.instance.restorePurchases('u'),
      throwsA(isA<SubscriptionUnavailableException>()),
    );
  });
}
