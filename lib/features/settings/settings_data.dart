/// The menu of the Settings tab: its groups and rows.
///
/// Only stable ids live here. The words are resolved from the app language
/// (ARB files) by the screen, so a language change reaches every row.
library;

import 'package:flutter/material.dart';

/// What is written at the end of a row.
enum SettingsTrailing {
  /// The language the app is shown in, in its own name.
  currentLanguage,

  /// The format of the data export.
  exportFormat,

  /// The installed version of the app.
  appVersion,
}

/// One row of the menu.
class SettingsMenuItem {
  const SettingsMenuItem({
    required this.id,
    required this.icon,
    this.trailing,
    this.image,
    this.showProBadge = false,
    this.highlightIcon = false,
  });

  /// Stable key: used to find the page to open and the row's title.
  final String id;

  final IconData icon;

  /// A muted value at the end of the row (null = none).
  final SettingsTrailing? trailing;

  /// A picture from the app's assets shown instead of the icon (null = the
  /// icon). The Language row shows the flag of the current language instead.
  final String? image;

  /// A "PRO" pill (the Subscription row).
  final bool showProBadge;

  /// A tinted icon box (the Subscription star).
  final bool highlightIcon;
}

/// A labelled section of the menu.
class SettingsGroup {
  const SettingsGroup({required this.id, required this.items});

  /// Stable key of the section's label.
  final String id;

  final List<SettingsMenuItem> items;
}

class SettingsData {
  SettingsData._();

  /// The groups in the order they are shown.
  static const List<SettingsGroup> groups = [
    SettingsGroup(
      id: 'preferences',
      items: [
        SettingsMenuItem(
          id: 'notifications',
          icon: Icons.notifications_none_rounded,
          image: 'assets/images/notification_bell.png',
        ),
        SettingsMenuItem(
          id: 'language',
          icon: Icons.language_rounded,
          trailing: SettingsTrailing.currentLanguage,
        ),
        SettingsMenuItem(
          id: 'accessibility',
          icon: Icons.accessibility_new_rounded,
          image: 'assets/images/accessibility.png',
        ),
        SettingsMenuItem(
          id: 'allergies',
          icon: Icons.medical_services_rounded,
          image: 'assets/images/allergy2.jpg',
        ),
        SettingsMenuItem(
          id: 'community',
          icon: Icons.groups_rounded,
          image: 'assets/images/community.png',
        ),
      ],
    ),
    SettingsGroup(
      id: 'accountPlan',
      items: [
        SettingsMenuItem(
          id: 'privacySecurity',
          icon: Icons.shield_outlined,
          image: 'assets/images/privacy.png',
        ),
        SettingsMenuItem(
          id: 'subscription',
          icon: Icons.star_rounded,
          image: 'assets/images/subsciptions.png',
          showProBadge: true,
          highlightIcon: true,
        ),
        SettingsMenuItem(
          id: 'dataExport',
          icon: Icons.download_rounded,
          image: 'assets/images/data_export.png',
          trailing: SettingsTrailing.exportFormat,
        ),
      ],
    ),
    SettingsGroup(
      id: 'supportLegal',
      items: [
        SettingsMenuItem(
          id: 'helpSupport',
          icon: Icons.help_outline_rounded,
          image: 'assets/images/help_support.png',
        ),
        SettingsMenuItem(
          id: 'about',
          icon: Icons.info_outline_rounded,
          image: 'assets/images/about.png',
          trailing: SettingsTrailing.appVersion,
        ),
      ],
    ),
  ];
}
