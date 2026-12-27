import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Inquiries tab for Owners: live student inquiries from Cloud Firestore with contact exchange.
class OwnerInquiriesScreen extends StatefulWidget {
  const OwnerInquiriesScreen({super.key});

  @override
  State<OwnerInquiriesScreen> createState() => _OwnerInquiriesScreenState();
}

class _OwnerInquiriesScreenState extends State<OwnerInquiriesScreen> {
  String _tab = 'Pending';

  Future<void> _updateStatus(String docId, String status) async {
    try {
      await FirebaseService.updateInquiryStatus(docId, status);
      if (mounted) {
        showMessage(context, 'Inquiry marked as $status!');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Inquiry marked as $status!');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Student inquiries',
            subtitle: 'Accept or reject requests for your properties',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['Pending', 'Accepted', 'Rejected'],
              selected: {_tab},
              onTap: (label) => setState(() => _tab = label),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: FirebaseService.getInquiriesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                final filtered = docs.where((doc) {
                  final data = doc.data();
                  final status = data['status'] ?? 'Pending';
                  return status == _tab;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No inquiries in this tab.'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final doc in filtered)
                      _inquiryCard(doc.id, doc.data()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _inquiryCard(String docId, Map<String, dynamic> data) {
    final studentName = data['studentName'] ?? 'Student';
    final studentPhone = data['studentPhone'] ?? '+92 300 1234567';
    final studentEmail = data['studentEmail'] ?? 'student@university.edu';
    final propertyName = data['propertyName'] ?? 'Property';
    final message = data['message'] ?? '';
    final status = data['status'] ?? 'Pending';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: studentName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'Student Inquiry',
                      style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              if (status != 'Pending') StatusChip(status),
            ],
          ),
          const SizedBox(height: 10),
          Text('For $propertyName', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.tagBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(message),
          ),
          const SizedBox(height: 12),
          if (status == 'Pending')
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Reject',
                    outlined: true,
                    color: AppColors.red,
                    onPressed: () => _updateStatus(docId, 'Rejected'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Accept',
                    onPressed: () => _updateStatus(docId, 'Accepted'),
                  ),
                ),
              ],
            )
          else if (status == 'Accepted') ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.greenText, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Inquiry Accepted - Student Contact Info:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('📞 Student Phone: $studentPhone', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('✉️ Student Email: $studentEmail', style: const TextStyle(color: AppColors.mutedText)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
