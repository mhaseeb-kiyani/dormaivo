import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Inquiries tab: the requests the student sent, with their status.
class InquiriesScreen extends StatefulWidget {
  const InquiriesScreen({super.key});

  @override
  State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  String _tab = 'All';

  @override
  Widget build(BuildContext context) {
    final shown = studentInquiries
        .where((inquiry) => _tab == 'All' || inquiry.status == _tab)
        .toList();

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
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [for (final inquiry in shown) _InquiryCard(inquiry: inquiry)],
            ),
          ),
        ],
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final Inquiry inquiry;

  const _InquiryCard({required this.inquiry});

  @override
  Widget build(BuildContext context) {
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
                      inquiry.propertyName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      inquiry.time,
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              StatusChip(inquiry.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(inquiry.message, style: const TextStyle(color: AppColors.mutedText)),
        ],
      ),
    );
  }
}
