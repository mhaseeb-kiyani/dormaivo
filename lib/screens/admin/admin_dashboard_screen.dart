import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Dashboard tab for Admins: live counts and attention items from Cloud Firestore.
class AdminDashboardScreen extends StatelessWidget {
  final void Function(int tabIndex) onOpenTab;

  const AdminDashboardScreen({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Dashboard',
            subtitle: 'Platform overview live from Cloud Firestore',
            trailing: LogoutButton(),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseService.getUsersStream(),
              builder: (context, usersSnapshot) {
                return StreamBuilder(
                  stream: FirebaseService.getPropertiesStream(),
                  builder: (context, propertiesSnapshot) {
                    return StreamBuilder(
                      stream: FirebaseService.getInquiriesStream(),
                      builder: (context, inquiriesSnapshot) {
                        return StreamBuilder(
                          stream: FirebaseService.getReportsStream(),
                          builder: (context, reportsSnapshot) {
                            final userDocs = usersSnapshot.data?.docs ?? [];
                            final studentsCount = userDocs.where((u) => (u.data()['role'] ?? '').toString().toLowerCase() == 'student').length;
                            final ownersCount = userDocs.where((u) => (u.data()['role'] ?? '').toString().toLowerCase() == 'owner').length;

                            final propertiesList = propertiesSnapshot.data ?? [];
                            final activeListings = propertiesList.where((p) => p.status == 'Approved').length;
                            final pendingListings = propertiesList.where((p) => p.status == 'Pending').length;

                            final inquiriesCount = inquiriesSnapshot.data?.docs.length ?? 0;
                            final openReportsCount = reportsSnapshot.data?.docs.where((r) => !(r.data()['resolved'] ?? false)).length ?? 0;

                            return ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: _StatCard(label: 'Students', value: studentsCount)),
                                    const SizedBox(width: 12),
                                    Expanded(child: _StatCard(label: 'Owners', value: ownersCount)),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Expanded(child: _StatCard(label: 'Active listings', value: activeListings)),
                                    const SizedBox(width: 12),
                                    Expanded(child: _StatCard(label: 'Inquiries', value: inquiriesCount)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const SectionTitle('Needs your attention'),
                                _AttentionCard(
                                  count: pendingListings,
                                  text: 'Listings waiting for approval',
                                  onTap: () => onOpenTab(2),
                                ),
                                _AttentionCard(
                                  count: openReportsCount,
                                  text: 'Open reports and complaints',
                                  onTap: () => onOpenTab(3),
                                ),
                                const SizedBox(height: 8),
                                const SectionTitle('Recent activity'),
                                const AppCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Real-time database sync active'),
                                      SizedBox(height: 10),
                                      Text('Live users, listings & inquiries connected'),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.mutedText)),
          Text('$value', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  final int count;
  final String text;
  final VoidCallback onTap;

  const _AttentionCard({required this.count, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.amberText,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold))),
            const Icon(Icons.chevron_right, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}
