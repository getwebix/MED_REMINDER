import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/locale/locale_controller.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/services/app_info_service.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/language_flag.dart';
import 'language_data.dart';
import 'settings_data.dart';
import '../../core/profile/profile_access.dart';

String _groupLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'preferences' => l10n.settingsGroupPreferences,
    'accountPlan' => l10n.settingsGroupAccountPlan,
    _ => l10n.settingsGroupSupportLegal,
  };
}

/// The title of a menu row.
String settingsItemTitle(AppLocalizations l10n, String id) {
  return switch (id) {
    'notifications' => l10n.settingsNotifications,
    'language' => l10n.settingsLanguage,
    'accessibility' => l10n.settingsAccessibility,
    'privacySecurity' => l10n.settingsPrivacySecurity,
    'subscription' => l10n.settingsSubscription,
    'dataExport' => l10n.settingsDataExport,
    'helpSupport' => l10n.settingsHelpSupport,
    'allergies' => l10n.medsAllergies,
    'community' => l10n.communityTitle,
    _ => l10n.settingsAbout,
  };
}

String _trailingText(AppLocalizations l10n, SettingsTrailing trailing) {
  return switch (trailing) {
    SettingsTrailing.currentLanguage => _languageName(),
    SettingsTrailing.exportFormat => l10n.settingsDataExportTrailing,
    SettingsTrailing.appVersion => 'v${AppInfoService.instance.version}',
  };
}

/// The name of the language the app is shown in, in its own words.
String _languageName() {
  final code = LocaleController.instance.localeCode;
  for (final option in LanguageData.languages) {
    if (option.code == code) return option.label;
  }
  return code;
}

/// A white tappable card with the soft shadow shared by this screen.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardShadow,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

final _cardShadow = BoxDecoration(
  borderRadius: BorderRadius.circular(12),
  boxShadow: const [
    BoxShadow(
      color: AppColors.permissionsCardShadow,
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ],
);

/// The person at the top: picture, name and the sign-in email. It opens the
/// account page.
class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.email,
    required this.onTap,
  });

  /// The email the person signed in with (null or empty: nothing is shown).
  final String? email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final address = email?.trim() ?? '';
    return SettingsCard(
      onTap: onTap,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          ProfileController.instance,
          ProfileAccessController.instance,
        ]),
        builder: (context, child) {
          return Row(
            children: [
              // The account's own picture: on someone else's shared profile
              // the owner's picture would sit next to this person's name.
              AppAvatar(
                size: 56,
                useSelectedProfileImage:
                    ProfileAccessController.instance.value.isOwner,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accountNameFor(ProfileController.instance.displayName),
                      key: const Key('settings-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.permissionsHeader,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        address,
                        key: const Key('settings-email'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.permissionsSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.reportSurfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.permissionsSecondary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A heading and the rows of one section.
class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({
    super.key,
    required this.group,
    required this.onItemTap,
  });

  final SettingsGroup group;
  final ValueChanged<SettingsMenuItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            _groupLabel(l10n, group.id).toUpperCase(),
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Container(
          decoration: _cardShadow,
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < group.items.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.reportChipHigh,
                    ),
                  SettingsRow(
                    item: group.items[i],
                    onTap: () => onItemTap(group.items[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One row of the menu.
class SettingsRow extends StatelessWidget {
  const SettingsRow({super.key, required this.item, required this.onTap});

  final SettingsMenuItem item;
  final VoidCallback onTap;

  /// The picture at the start of the row: the flag of the current language
  /// (Language), the row's own picture, or its icon.
  Widget _leading() {
    const size = 36.0;
    if (item.trailing == SettingsTrailing.currentLanguage) {
      return ListenableBuilder(
        listenable: LocaleController.instance,
        builder: (context, _) => Container(
          key: const Key('settings-leading-flag'),
          width: size,
          height: size,
          alignment: Alignment.center,
          child: LanguageFlagImage(
            code: LocaleController.instance.localeCode,
            size: size,
          ),
        ),
      );
    }
    final image = item.image;
    final icon = Icon(item.icon, size: 20, color: AppColors.permissionsHeader);
    return Container(
      key: Key('settings-leading-${item.id}'),
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: item.highlightIcon
            ? AppColors.reportVitalsTile
            : AppColors.permissionsChipFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: image == null
          ? icon
          : Image.asset(
              image,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: 120,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => icon,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trailing = item.trailing;

    return InkWell(
      key: Key('settings-row-${item.id}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              _leading(),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  settingsItemTitle(l10n, item.id),
                  style: const TextStyle(
                    color: AppColors.permissionsHeader,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                // The language can change while this row is on screen.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: ListenableBuilder(
                    listenable: LocaleController.instance,
                    builder: (context, _) => Text(
                      _trailingText(l10n, trailing),
                      key: Key('settings-trailing-${item.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.permissionsSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (item.showProBadge) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.formAccent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.settingsPro,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.permissionsSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The red Log out button.
class SettingsLogOutButton extends StatelessWidget {
  const SettingsLogOutButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: _cardShadow,
      child: Material(
        color: AppColors.permissionsErrorContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('settings-logout'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: AppColors.permissionsErrorText,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.settingsLogOut,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.permissionsErrorText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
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

/// The installed version and build, at the bottom.
class SettingsFooter extends StatelessWidget {
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Text(
      l10n.settingsFooterVersion(
        AppInfoService.instance.version,
        AppInfoService.instance.buildNumber,
      ),
      key: const Key('settings-footer'),
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.permissionsSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }
}
