import 'package:flutter/material.dart';

import 'owner_add_screen.dart';
import 'owner_inquiries_screen.dart';
import 'owner_profile_screen.dart';
import 'owner_properties_screen.dart';

/// The owner's main screen: the current tab plus the bottom navigation bar.
class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const OwnerPropertiesScreen(),
      // After submitting a new listing, go back to the Properties tab.
      OwnerAddScreen(onDone: () => setState(() => _tab = 0)),
      const OwnerInquiriesScreen(),
      const OwnerProfileScreen(),
    ];

    return Scaffold(
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_work_outlined), label: 'Properties'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Add listing'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Inquiries'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
