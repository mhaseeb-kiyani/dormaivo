import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Users tab: block, unblock or delete students and owners.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _tab = 'Students';
  String _search = '';

  Future<void> _delete(AppUser user) async {
    final confirmed = await confirmDelete(context, 'Delete ${user.name}?');
    if (confirmed && mounted) {
      // Later: delete the account in Firebase.
      setState(() => users.remove(user));
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = _tab == 'Students' ? 'Student' : 'Owner';
    final shown = users.where((user) {
      final text = _search.toLowerCase();
      return user.role == role &&
          (user.name.toLowerCase().contains(text) || user.email.toLowerCase().contains(text));
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(title: 'Manage users', subtitle: 'Students and property owners'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              onChanged: (value) => setState(() => _search = value),
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['Students', 'Owners'],
              selected: {_tab},
              onTap: (label) => setState(() => _tab = label),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [for (final user in shown) _userCard(user)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _userCard(AppUser user) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Avatar(name: user.name, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      user.email,
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              StatusChip(user.isBlocked ? 'Blocked' : 'Active'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: user.isBlocked ? 'Unblock' : 'Block',
                  outlined: true,
                  onPressed: () => setState(() => user.isBlocked = !user.isBlocked),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Delete',
                  outlined: true,
                  color: AppColors.red,
                  onPressed: () => _delete(user),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
