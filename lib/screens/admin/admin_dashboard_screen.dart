import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../widgets.dart';

/// Dashboard tab: counts and the things that need the admin's attention.
/// onOpenTab opens another tab (2 = Listings, 3 = Reports).
class AdminDashboardScreen extends StatelessWidget {
  final void Function(int tabIndex) onOpenTab;

  const AdminDashboardScreen({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final students = users.where((u) => u.role == 'Student').length;
    final owners = users.where((u) => u.role == 'Owner').length;
    final activeListings = properties.where((p) => p.status == 'Approved').length;
    final pendingListings = properties.where((p) => p.status == 'Pending').length;
    final openReports = reports.where((r) => !r.resolved).length;

    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Dashboard',
            subtitle: 'Platform overview',
            trailing: LogoutButton(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Expanded(child: _StatCard(label: 'Students', value: students)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'Owners', value: owners)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _StatCard(label: 'Active listings', value: activeListings)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'Inquiries', value: ownerInquiries.length)),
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
                  count: openReports,
                  text: 'Open reports and complaints',
                  onTap: () => onOpenTab(3),
                ),
                const SizedBox(height: 8),
                const SectionTitle('Recent activity'),
                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('New owner registered · 10 min ago'),
                      SizedBox(height: 10),
                      Text('A listing was submitted for approval · 1 hour ago'),
                      SizedBox(height: 10),
                      Text('A listing was reported as misleading · 3 hours ago'),
                    ],
                  ),
                ),
              ],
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
