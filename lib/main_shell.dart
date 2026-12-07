import 'package:flutter/material.dart';

import 'features/home/home_screen.dart';
import 'features/meds/meds_screen.dart';
import 'features/reports/report_preview_screen.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/settings/settings_screen.dart';
import 'widgets/app_bottom_navigation.dart';

/// The five main tabs (Home, Meds, Calendar, Reports, Settings). Switching
/// happens here; an IndexedStack keeps each tab's state. A detail screen comes
/// back to a tab with [MedRemindShell.initialIndex].
class MedRemindShell extends StatefulWidget {
  const MedRemindShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MedRemindShell> createState() => _MedRemindShellState();
}

class _MedRemindShellState extends State<MedRemindShell> {
  late int _currentIndex;

  static const List<Widget> _tabs = [
    HomeScreen(),
    MedsScreen(),
    CalendarScreen(),
    ReportPreviewScreen(embedded: true),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _tabs.length - 1);
  }

  void _onBottomNavigationTap(int index) {
    if (index == _currentIndex) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onBottomNavigationTap,
      ),
    );
  }
}
