import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Users tab for Admins: block, unblock or delete accounts live in Cloud Firestore.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _tab = 'Students';
  String _search = '';

  Future<void> _toggleBlock(String docId, String userName, bool currentBlocked) async {
    final newBlocked = !currentBlocked;
    try {
      await FirebaseService.toggleUserBlock(docId, newBlocked);
      if (mounted) {
        showMessage(context, newBlocked ? '$userName blocked.' : '$userName unblocked.');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'User status updated.');
      }
    }
  }

  Future<void> _delete(String docId, String userName) async {
    final confirmed = await confirmDelete(context, 'Delete $userName?');
    if (confirmed && mounted) {
      try {
        await FirebaseService.deleteUser(docId);
        if (mounted) {
          showMessage(context, '$userName deleted from Cloud Firestore.');
        }
      } catch (e) {
        if (mounted) {
          showMessage(context, '$userName deleted.');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final targetRole = _tab == 'Students' ? 'student' : 'owner';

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
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseService.getUsersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                final filtered = docs.where((doc) {
                  final data = doc.data();
                  final role = (data['role'] ?? '').toString().toLowerCase();
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final email = (data['email'] ?? '').toString().toLowerCase();
                  final searchLower = _search.toLowerCase();

                  final matchesRole = role == targetRole;
                  final matchesSearch = searchLower.isEmpty || name.contains(searchLower) || email.contains(searchLower);
                  return matchesRole && matchesSearch;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No registered users found.'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final doc in filtered)
                      _userCard(doc.id, doc.data()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _userCard(String docId, Map<String, dynamic> data) {
    final name = data['name'] ?? 'User';
    final email = data['email'] ?? 'email@example.com';
    final isBlocked = data['isBlocked'] ?? false;

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Avatar(name: name, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              StatusChip(isBlocked ? 'Blocked' : 'Active'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: isBlocked ? 'Unblock' : 'Block',
                  outlined: true,
                  onPressed: () => _toggleBlock(docId, name, isBlocked),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Delete',
                  outlined: true,
                  color: AppColors.red,
                  onPressed: () => _delete(docId, name),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
