import '../profile/local_profile_repository.dart';
import '../profile/profile_controller.dart';
import '../streak_history.dart';
import 'account_deletion_service.dart';
import 'ai_consent_service.dart';
import 'community_session.dart';
import '../account_deletion_policy.dart';

/// Forgets what the app holds about the account that just left this phone.
class AccountSession {
  AccountSession._();

  /// Call when the signed-in account goes away or changes.
  static Future<void> forget() async {
    CommunitySession.clear();
    StreakHistoryRegistry.instance.clear();
    AiConsentService.instance.reset();
    AccountDeletionService.instance.status.value = DeletionStatus.none;
    ProfileController.instance.clear();
    await LocalProfileRepository.forgetSelection();
  }
}
