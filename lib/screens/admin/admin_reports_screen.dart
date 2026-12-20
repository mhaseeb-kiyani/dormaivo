import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Reports tab: reported listings, reported users and complaints.
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _tab = 'Open';

  void _removeListing(Report report) {
    for (final property in properties) {
      if (property.name == report.title) property.status = 'Removed';
    }
    setState(() => report.resolved = true);
  }

  void _blockUser(Report report) {
    for (final user in users) {
      if (user.name == report.title) user.isBlocked = true;
    }
    setState(() => report.resolved = true);
  }

  @override
  Widget build(BuildContext context) {
    final shown = reports.where((report) => report.resolved == (_tab == 'Resolved')).toList();

    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Reports',
            subtitle: 'Reported listings, users and complaints',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['Open', 'Resolved'],
              selected: {_tab},
              onTap: (label) => setState(() => _tab = label),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No reports here.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [for (final report in shown) _reportCard(report)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(Report report) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusChip(report.type),
              Text(report.time, style: const TextStyle(fontSize: 13, color: AppColors.mutedText)),
            ],
          ),
          const SizedBox(height: 10),
          Text(report.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(report.details, style: const TextStyle(color: AppColors.mutedText)),
          if (!report.resolved) ...[
            const SizedBox(height: 12),
            if (report.type == 'Listing report') ...[
              AppButton(
                text: 'Remove listing',
                outlined: true,
                color: AppColors.red,
                onPressed: () => _removeListing(report),
              ),
              const SizedBox(height: 8),
            ],
            if (report.type == 'User report') ...[
              AppButton(
                text: 'Block user',
                outlined: true,
                color: AppColors.red,
                onPressed: () => _blockUser(report),
              ),
              const SizedBox(height: 8),
            ],
            AppButton(
              text: 'Mark as resolved',
              onPressed: () => setState(() => report.resolved = true),
            ),
          ],
        ],
      ),
    );
  }
}
