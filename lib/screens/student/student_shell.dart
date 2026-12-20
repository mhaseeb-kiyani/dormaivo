import 'package:flutter/material.dart';

import '../../app_colors.dart';
import 'home_screen.dart';
import 'inquiries_screen.dart';
import 'roommate_profile_screen.dart';
import 'roommates_screen.dart';
import 'saved_screen.dart';

/// The student's main screen: the current tab plus the bottom navigation bar.
class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const HomeScreen(),
      const SavedScreen(),
      const RoommatesScreen(),
      const InquiriesScreen(),
      RoommateProfileScreen(onSaved: () => setState(() => _tab = 2)),
    ];

    return Scaffold(
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: AppColors.red),
            label: 'Saved',
          ),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Roommates'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Inquiries'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
