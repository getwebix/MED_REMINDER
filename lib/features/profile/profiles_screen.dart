import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/skeleton.dart';
import 'invite_member_screen.dart';
import 'join_screen.dart';
import 'member_permissions_screen.dart';
import 'profiles_data.dart';
import 'profiles_source.dart';

/// Profiles: the profiles the signed-in user belongs to (their own and the
/// ones they look after). Tapping one switches the whole app to it. The list
/// is live: a profile added or removed elsewhere shows up here by itself.
///
/// Each card shows how many active medicines the profile has (left out when
/// that cannot be read, never a made-up 0). The owner of a profile can open
/// its Permissions.
///
/// [source] is for tests (null = Firestore).
class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key, this.source});

  final ProfilesSource? source;

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  late final ProfilesSource _source = widget.source ?? FirebaseProfilesSource();

  late Stream<List<ManagedProfile>> _profilesStream = _source.watch();

  /// One medicine-count read per profile (kept, so a rebuild does not read
  /// again).
  final Map<String, Future<int?>> _counts = {};

  /// The profiles of the last list shown.
  List<ManagedProfile> _latest = const [];

  String? get _activeMemberId => ProfileController.instance.memberId;

  Future<int?> _countFor(String profileId) => _counts.putIfAbsent(
    profileId,
    () => _source.activeMedicationCount(profileId),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  Future<void> _switchProfile(ManagedProfile profile) async {
    if (_activeMemberId == profile.memberId) {
      Navigator.of(context).maybePop();
      return;
    }

    final l10n = AppLocalizations.of(context);
    await ProfileController.instance.selectProfile(
      memberId: profile.memberId,
      displayName: profile.displayName,
      profileImagePath: profile.imagePath,
    );
    if (!mounted) return;

    _showMessage(l10n.homeSwitchedMember(profile.displayName));
    Navigator.of(context).maybePop();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // The status bar style is set for this screen only and reverts on pop.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    child: _buildContent(),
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
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('profiles-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).profilesTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 35,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<ManagedProfile>>(
      stream: _profilesStream,
      builder: (context, snapshot) {
        final profiles = snapshot.data;
        if (profiles != null) _latest = profiles;
        final waiting =
            snapshot.connectionState == ConnectionState.waiting &&
            profiles == null;

        Widget list;
        if (waiting) {
          list = const SkeletonList(count: 2);
        } else if (snapshot.hasError && profiles == null) {
          list = SizedBox(
            height: 220,
            child: ErrorRetryView(
              error: AppException.fromAny(snapshot.error!),
              retryKey: const Key('profiles-retry'),
              onRetry: () => setState(() => _profilesStream = _source.watch()),
            ),
          );
        } else if (profiles == null || profiles.isEmpty) {
          list = EmptyStateView(
            icon: Icons.person_off_rounded,
            title: l10n.profilesEmptyTitle,
            message: l10n.profilesEmptyMessage,
          );
        } else {
          list = Column(
            children: [
              for (final profile in profiles) ...[
                _buildProfileCard(profile),
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (profiles != null)
              Text(
                l10n.profilesManagedTitle(profiles.length).toUpperCase(),
                key: const Key('profiles-count'),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              l10n.profilesHint,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            list,
            _buildAddInviteCard(),
            const SizedBox(height: 12),
            _buildJoinCard(),
            const SizedBox(height: 14),
            _buildAccessNote(),
          ],
        );
      },
    );
  }

  // ============================================================
  // PROFILE CARD
  // ============================================================

  Widget _buildProfileCard(ManagedProfile profile) {
    final l10n = AppLocalizations.of(context);
    final relationship = RelationshipTexts.of(
      l10n,
      stored: profile.relationship,
      isSelf: profile.isSelf,
    );

    // The card follows the selected profile live.
    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, _) {
        final isActive = _activeMemberId == profile.memberId;

        return Semantics(
          button: true,
          selected: isActive,
          child: InkWell(
            key: Key('profile-card-${profile.memberId}'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => _switchProfile(profile),
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive ? AppColors.formAccent : AppColors.divider,
                  width: isActive ? 1.3 : 1,
                ),
              ),
              child: Row(
                children: [
                  _buildProfileAvatar(profile, isActive),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(height: 4),
                          _buildActiveBadge(),
                        ],
                        const SizedBox(height: 3),
                        _buildSubtitle(profile, relationship),
                        if (profile.isOwner && profile.sharedWith > 0)
                          _buildSharedWith(profile),
                      ],
                    ),
                  ),
                  if (profile.isOwner)
                    _buildPermissionsButton(profile)
                  else if (!profile.isSelf)
                    _buildLeaveButton(profile),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// "Mother · 2 active medicines" (the count joins in when it is read).
  Widget _buildSubtitle(ManagedProfile profile, String relationship) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<int?>(
      future: _countFor(profile.memberId),
      builder: (context, snapshot) {
        final count = snapshot.data;
        final text = count == null
            ? relationship
            : '$relationship · ${l10n.profilesMedCount(count)}';
        return Text(
          text,
          key: Key('profile-sub-${profile.memberId}'),
          style: const TextStyle(color: AppColors.textTeal, fontSize: 12),
        );
      },
    );
  }

  /// "Shared with 2 people": who joined with an invite code; opens the list.
  Widget _buildSharedWith(ManagedProfile profile) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      key: Key('profile-shared-${profile.memberId}'),
      onTap: () => _openMemberPermissions(profile),
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.group_outlined,
                size: 15,
                color: AppColors.formAccent,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l10n.profilesSharedWith(profile.sharedWith),
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionsButton(ManagedProfile profile) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      key: Key('profile-permissions-${profile.memberId}'),
      tooltip: l10n.profilesPermissionsFor(profile.displayName),
      onPressed: () => _openMemberPermissions(profile),
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        backgroundColor: AppColors.manageIconFill,
      ),
      icon: const Icon(
        Icons.manage_accounts_outlined,
        size: 20,
        color: AppColors.formAccent,
      ),
    );
  }

  Widget _buildLeaveButton(ManagedProfile profile) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      key: Key('profile-leave-${profile.memberId}'),
      tooltip: l10n.leaveTooltip(profile.displayName),
      onPressed: () => _leave(profile),
      style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      icon: const Icon(
        Icons.logout_rounded,
        size: 20,
        color: AppColors.textSecondary,
      ),
    );
  }

  Future<void> _leave(ManagedProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.leaveTitle(profile.displayName)),
        content: Text(l10n.leaveBody(profile.displayName)),
        actions: [
          TextButton(
            key: const Key('profile-leave-cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('profile-leave-confirm'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.leaveAction,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    try {
      await _source.leave(profile.memberId);
    } catch (e) {
      debugPrint('Profiles: leave failed — $e');
      if (!mounted) return;
      _showMessage(l10n.leaveFailed);
      return;
    }
    if (!mounted) return;
    _counts.remove(profile.memberId);
    // Leaving the profile that is on screen: go back to the user's own.
    if (_activeMemberId == profile.memberId) {
      final own = _latest.where((p) => p.isSelf).firstOrNull;
      if (own != null) {
        await ProfileController.instance.selectProfile(
          memberId: own.memberId,
          displayName: own.displayName,
          profileImagePath: own.imagePath,
        );
      }
    }
    if (!mounted) return;
    _showMessage(l10n.leaveDone(profile.displayName));
  }

  void _openMemberPermissions(ManagedProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => MemberPermissionsScreen(
          profileId: profile.memberId,
          profileName: profile.displayName,
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(ManagedProfile profile, bool isActive) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppAvatar(
          size: 46,
          imagePath: profile.imagePath,
          useSelectedProfileImage: false,
          ringColor: isActive ? AppColors.formAccent : null,
          ringWidth: isActive ? 2 : 0,
        ),
        if (isActive)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 10,
                color: AppColors.surface,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveBadge() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.avatarSelected.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.avatarSelected),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              l10n.profilesActive,
              style: const TextStyle(
                color: AppColors.avatarSelected,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ADD / INVITE + NOTE
  // ============================================================

  Widget _buildAddInviteCard() {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('profiles-add-invite'),
        borderRadius: BorderRadius.circular(14),
        onTap: _openAddInvite,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.upcomingBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 19,
                  color: AppColors.textTeal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.profilesAddInvite,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.fieldHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJoinCard() {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('profiles-join'),
        borderRadius: BorderRadius.circular(14),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const JoinScreen())),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.upcomingBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.vpn_key_outlined,
                  size: 19,
                  color: AppColors.textTeal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profilesJoin,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.profilesJoinSub,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.fieldHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What the permissions mean, in plain words. (It used to promise
  /// "HIPAA-compliant encryption", which this app cannot claim.)
  Widget _buildAccessNote() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.upcomingBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textTeal.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 16,
            color: AppColors.textTeal,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.profilesAccessNote,
              style: const TextStyle(
                color: AppColors.textTeal,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddInvite() async {
    // The invite screen tells the user what happened itself; the list
    // updates by itself (it is live).
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const InviteMemberScreen()));
  }
}
