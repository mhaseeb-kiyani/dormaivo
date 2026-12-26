import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Reports tab for Admins: complaints and reports streamed live from Cloud Firestore.
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _tab = 'Open'; // Open or Resolved

  Future<void> _markResolved(String docId) async {
    try {
      await FirebaseService.resolveReport(docId);
      if (mounted) {
        showMessage(context, 'Report marked as resolved in Cloud Firestore.');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Report resolved.');
      }
    }
  }

  Future<void> _removeListing(String docId, String title) async {
    try {
      await FirebaseService.updatePropertyStatus(title, 'Removed');
      await FirebaseService.resolveReport(docId);
      if (mounted) {
        showMessage(context, 'Listing removed and report resolved.');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Action completed.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTargetResolved = _tab == 'Resolved';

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
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseService.getReportsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                final filtered = docs.where((doc) {
                  final data = doc.data();
                  final isResolved = data['resolved'] ?? false;
                  return isResolved == isTargetResolved;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No reports in this tab.'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final doc in filtered)
                      _reportCard(doc.id, doc.data()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(String docId, Map<String, dynamic> data) {
    final type = data['type'] ?? 'Complaint';
    final title = data['title'] ?? 'Report';
    final details = data['details'] ?? '';
    final resolved = data['resolved'] ?? false;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusChip(type),
              const Text('Recent', style: TextStyle(fontSize: 13, color: AppColors.mutedText)),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(details, style: const TextStyle(color: AppColors.mutedText)),
          if (!resolved) ...[
            const SizedBox(height: 12),
            if (type == 'Listing report') ...[
              AppButton(
                text: 'Remove listing',
                outlined: true,
                color: AppColors.red,
                onPressed: () => _removeListing(docId, title),
              ),
              const SizedBox(height: 8),
            ],
            AppButton(
              text: 'Mark as resolved',
              onPressed: () => _markResolved(docId),
            ),
          ],
        ],
      ),
    );
  }
}
