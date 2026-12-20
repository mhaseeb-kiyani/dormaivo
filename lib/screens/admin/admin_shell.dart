import 'package:flutter/material.dart';

import 'admin_dashboard_screen.dart';
import 'admin_listings_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';

/// The admin's main screen: the current tab plus the bottom navigation bar.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      AdminDashboardScreen(onOpenTab: (index) => setState(() => _tab = index)),
      const AdminUsersScreen(),
      const AdminListingsScreen(),
      const AdminReportsScreen(),
    ];

    return Scaffold(
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.home_work_outlined), label: 'Listings'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Reports'),
        ],
      ),
    );
  }
}
