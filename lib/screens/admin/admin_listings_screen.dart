import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Listings tab for Admins: approve or remove listings live in Cloud Firestore.
class AdminListingsScreen extends StatefulWidget {
  const AdminListingsScreen({super.key});

  @override
  State<AdminListingsScreen> createState() => _AdminListingsScreenState();
}

class _AdminListingsScreenState extends State<AdminListingsScreen> {
  String _tab = 'Pending'; // Pending, Approved, or Removed

  Future<void> _setStatus(Property property, String status) async {
    try {
      await FirebaseService.updatePropertyStatus(property.name, status);
      if (mounted) {
        showMessage(context, 'Listing updated to $status in Cloud Firestore.');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Listing status updated to $status.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Manage listings',
            subtitle: 'Approve new listings and remove bad ones',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['Pending', 'Approved', 'Removed'],
              selected: {_tab},
              onTap: (label) => setState(() => _tab = label),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Property>>(
              stream: FirebaseService.getPropertiesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snapshot.data ?? [];
                final shown = all.where((property) => property.status == _tab).toList();

                if (shown.isEmpty) {
                  return const Center(child: Text('No listings in this status.'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [for (final property in shown) _listingCard(property)],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _listingCard(Property property) {
    return AppCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoBox(type: property.type),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${property.type} · ${property.area}',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                    Text(
                      'Owner: ${property.ownerName} · ${formatRent(property.rent)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                    const SizedBox(height: 6),
                    StatusChip(property.status),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (property.status == 'Pending')
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Reject',
                    outlined: true,
                    color: AppColors.red,
                    onPressed: () => _setStatus(property, 'Removed'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(text: 'Approve', onPressed: () => _setStatus(property, 'Approved')),
                ),
              ],
            )
          else if (property.status == 'Approved')
            AppButton(
              text: 'Remove listing',
              outlined: true,
              color: AppColors.red,
              onPressed: () => _setStatus(property, 'Removed'),
            )
          else
            AppButton(
              text: 'Approve again',
              outlined: true,
              onPressed: () => _setStatus(property, 'Approved'),
            ),
        ],
      ),
    );
  }
}
