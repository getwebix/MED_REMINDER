import '../community/community_profile_controller.dart';
import '../community/community_safety.dart';
import 'community_profile_service.dart';
import 'community_safety_service.dart';

/// What the community keeps in memory for the signed-in account (its profile
/// and its block list). It must never outlive the account: a second account
/// on the same phone starts with nothing of the first one.
class CommunitySession {
  CommunitySession._();

  /// Forgets the profile and the block list of the account that was signed in.
  static void clear({
    CommunityProfileController? profile,
    CommunityBlocksController? blocks,
  }) {
    (profile ?? CommunityProfileService.instance).reset();
    (blocks ?? CommunitySafetyService.blocks).reset();
  }
}
