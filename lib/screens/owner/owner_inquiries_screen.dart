import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Inquiries tab: students who asked about the owner's properties.
class OwnerInquiriesScreen extends StatefulWidget {
  const OwnerInquiriesScreen({super.key});

  @override
  State<OwnerInquiriesScreen> createState() => _OwnerInquiriesScreenState();
}

class _OwnerInquiriesScreenState extends State<OwnerInquiriesScreen> {
  String _tab = 'Pending';

  void _setStatus(Inquiry inquiry, String status) {
    // Later: update the inquiry in Cloud Firestore.
    setState(() => inquiry.status = status);
  }

  @override
  Widget build(BuildContext context) {
    final shown = ownerInquiries.where((inquiry) => inquiry.status == _tab).toList();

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
            child: shown.isEmpty
                ? const Center(child: Text('Nothing here yet.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [for (final inquiry in shown) _inquiryCard(inquiry)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _inquiryCard(Inquiry inquiry) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: inquiry.studentName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inquiry.studentName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${inquiry.course} · ${inquiry.time}',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('For ${inquiry.propertyName}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.tagBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(inquiry.message),
          ),
          const SizedBox(height: 12),
          if (inquiry.status == 'Pending')
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Reject',
                    outlined: true,
                    color: AppColors.red,
                    onPressed: () => _setStatus(inquiry, 'Rejected'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(text: 'Accept', onPressed: () => _setStatus(inquiry, 'Accepted')),
                ),
              ],
            )
          else
            StatusChip(inquiry.status),
        ],
      ),
    );
  }
}
