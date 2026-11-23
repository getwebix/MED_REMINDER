import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/members/member_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';

// ============================================================
// DARK HEADER — selected profile + family + streak
// ============================================================

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    required this.dateLabel,
    required this.streakDays,
    this.selectedMemberImagePath,
    required this.selectedMemberName,
    required this.selectedMemberId,
    required this.members,
    required this.membersLoading,
    required this.onMemberTap,
    required this.onStreakTap,
    required this.onProfilePhotoTap,
    required this.onAddMemberTap,
    required this.onNotificationsTap,
    required this.hasAlert,
  });

  final String greeting;
  final String dateLabel;
  final int? streakDays;
  final String? selectedMemberImagePath;
  final String selectedMemberName;
  final String? selectedMemberId;
  final List<MemberProfile> members;
  final bool membersLoading;
  final ValueChanged<MemberProfile> onMemberTap;
  final VoidCallback onStreakTap;
  final VoidCallback onProfilePhotoTap;
  final VoidCallback onAddMemberTap;
  final VoidCallback onNotificationsTap;
  final bool hasAlert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: _content(context, l10n),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.accChangePhoto,
                    excludeSemantics: true,
                    onTap: onProfilePhotoTap,
                    child: GestureDetector(
                      key: const Key('home-photo'),
                      onTap: onProfilePhotoTap,
                      child: AppAvatar(
                        size: 34,
                        imagePath: selectedMemberImagePath,
                        useSelectedProfileImage: false,
                        ringColor: AppColors.surface,
                        ringWidth: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.homeGreetingWithName(greeting, selectedMemberName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n.inboxBellLabel,
                    excludeSemantics: true,
                    onTap: onNotificationsTap,
                    child: InkResponse(
                      key: const Key('home-bell'),
                      onTap: onNotificationsTap,
                      radius: 26,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.surface,
                              size: 24,
                            ),
                            // A dot only while something needs attention.
                            if (hasAlert)
                              Positioned(
                                top: 11,
                                right: 12,
                                child: Container(
                                  key: const Key('home-bell-dot'),
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.notificationDot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (membersLoading && members.isEmpty)
                const SizedBox(
                  height: 60,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < members.length; i++) ...[
                        if (i != 0) const SizedBox(width: 17),
                        HomeFamilyAvatar(
                          member: members[i],
                          isSelected: members[i].id == selectedMemberId,
                          onTap: () => onMemberTap(members[i]),
                        ),
                      ],
                      if (members.isNotEmpty) const SizedBox(width: 17),
                      HomeAddMemberButton(onTap: onAddMemberTap),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dateLabel,
                      style: const TextStyle(
                        color: AppColors.headerSubtext,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (streakDays != null)
                    Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        onTap: onStreakTap,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(
                            color: AppColors.formAccent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: AppColors.homeStreakFlame,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.homeDayStreak(streakDays!),
                                style: const TextStyle(
                                  color: AppColors.surface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.surface,
                                size: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FAMILY MEMBER AVATAR
// ============================================================

class HomeFamilyAvatar extends StatelessWidget {
  const HomeFamilyAvatar({
    super.key,
    required this.member,
    required this.isSelected,
    required this.onTap,
  });

  final MemberProfile member;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: member.displayName,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: Key('home-member-${member.id}'),
        onTap: onTap,
        child: Column(
          children: [
            AppAvatar(
              size: 40,
              imagePath: member.profileImagePath,
              useSelectedProfileImage: false,
              ringColor: isSelected
                  ? AppColors.avatarSelected
                  : AppColors.surface.withValues(alpha: 0.54),
              ringWidth: isSelected ? 2 : 1,
            ),
            const SizedBox(height: 4),
            Text(
              member.displayName,
              style: TextStyle(
                color: isSelected
                    ? AppColors.surface
                    : AppColors.surface.withValues(alpha: 0.70),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ADD MEMBER
// ============================================================

class HomeAddMemberButton extends StatelessWidget {
  const HomeAddMemberButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).homeAdd;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: const Key('home-add-member'),
        onTap: onTap,
        child: Column(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.transparent,
              child: Icon(Icons.add, color: AppColors.surface, size: 22),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: AppColors.surface.withValues(alpha: 0.70),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PROGRESS CARD
// ============================================================

class HomeProgressCard extends StatelessWidget {
  const HomeProgressCard({
    super.key,
    required this.progress,
    required this.taken,
    required this.pending,
    required this.missed,
  });

  final double progress;
  final int taken;
  final int pending;
  final int missed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.progressTrack,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.formAccent,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.homeDaily,
                      style: const TextStyle(
                        color: AppColors.formAccent,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dotStat(AppColors.success, l10n.homeStatTaken(taken)),
                const SizedBox(height: 8),
                _dotStat(AppColors.accentOrange, l10n.homeStatPending(pending)),
                const SizedBox(height: 8),
                _dotStat(AppColors.error, l10n.homeStatMissed(missed)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dotStat(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        // Flexible: a longer translation must not overflow the card.
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// QUICK ACCESS
// ============================================================

class HomeQuickAccess extends StatelessWidget {
  const HomeQuickAccess({
    super.key,
    required this.onVitalsTap,
    required this.onDoctorsTap,
    required this.onAssistantTap,
    required this.onProfilesTap,
  });

  final VoidCallback onVitalsTap;
  final VoidCallback onDoctorsTap;
  final VoidCallback onAssistantTap;
  final VoidCallback onProfilesTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      ('vitals', 'assets/images/vitals.png', l10n.homeQuickVitals, onVitalsTap),
      (
        'doctors',
        'assets/images/doctors.png',
        l10n.homeQuickDoctors,
        onDoctorsTap,
      ),
      (
        'assistant',
        'assets/images/AI_assets.png',
        l10n.homeQuickAI,
        onAssistantTap,
      ),
      (
        'family',
        'assets/images/family.png',
        l10n.homeQuickFamily,
        onProfilesTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeQuickAccess,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i != 0) const SizedBox(width: 7),
              Expanded(
                child: _QuickItem(
                  key: Key('home-quick-${items[i].$1}'),
                  image: items[i].$2,
                  label: items[i].$3,
                  onTap: items[i].$4,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuickItem extends StatelessWidget {
  const _QuickItem({
    super.key,
    required this.image,
    required this.label,
    required this.onTap,
  });

  final String image;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(9),
        elevation: 1.5,
        shadowColor: AppColors.textPrimary.withValues(alpha: 0.2),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  image,
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.formAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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
}

// ============================================================
// FILTER CHIP
// ============================================================

class HomeFilterChip extends StatelessWidget {
  const HomeFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.formAccent
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.formAccent),
              ),
              // A row (not an aligned box) so the chip is as wide as its text
              // even where the space is wide.
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.surface
                          : AppColors.formAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
