import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Inquiries tab for Students: real-time requests sent to property owners via Cloud Firestore.
class InquiriesScreen extends StatefulWidget {
  const InquiriesScreen({super.key});

  @override
  State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  String _tab = 'All';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'My inquiries',
            subtitle: 'Track the requests you sent to owners',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['All', 'Pending', 'Accepted', 'Rejected'],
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
                  return _tab == 'All' || status == _tab;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No inquiries sent yet.'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final doc in filtered)
                      _inquiryCard(doc.data()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _inquiryCard(Map<String, dynamic> data) {
    final propertyName = data['propertyName'] ?? 'Property';
    final ownerName = data['ownerName'] ?? 'Owner';
    final ownerPhone = data['ownerPhone'] ?? '+92 300 9876543';
    final ownerEmail = data['ownerEmail'] ?? 'owner@example.com';
    final message = data['message'] ?? '';
    final status = data['status'] ?? 'Pending';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightTeal,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.home_work_outlined, color: AppColors.darkTeal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      propertyName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Owner: $ownerName',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              StatusChip(status),
            ],
          ),
          const SizedBox(height: 10),
          Text(message, style: const TextStyle(color: AppColors.mutedText)),
          if (status == 'Accepted') ...[
            const SizedBox(height: 12),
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
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.greenText, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Inquiry Accepted by $ownerName',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('📞 Phone: $ownerPhone', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('✉️ Email: $ownerEmail', style: const TextStyle(color: AppColors.mutedText)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
