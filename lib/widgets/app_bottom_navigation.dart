import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../l10n/app_localizations.dart';

/// The app's one bottom bar: Home, Meds, Calendar, Reports, Settings. Only the
/// look is here; `MedRemindShell` switches the tabs.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,

      type: BottomNavigationBarType.fixed,

      backgroundColor: AppColors.surface,

      selectedItemColor: AppColors.formAccent,
      unselectedItemColor: AppColors.fieldHint,

      elevation: 6,

      // User-friendly readable size.
      iconSize: 23,

      selectedFontSize: 12,
      unselectedFontSize: 12,

      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),

      unselectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),

      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home_rounded),
          label: l10n.navHome,
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.medication_outlined),
          activeIcon: const Icon(Icons.medication_rounded),
          label: l10n.navMeds,
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.calendar_month_outlined),
          activeIcon: const Icon(Icons.calendar_month_rounded),
          label: l10n.navCalendar,
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.bar_chart_outlined),
          activeIcon: const Icon(Icons.bar_chart_rounded),
          label: l10n.navReports,
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings_rounded),
          label: l10n.navSettings,
        ),
      ],
    );
  }
}
