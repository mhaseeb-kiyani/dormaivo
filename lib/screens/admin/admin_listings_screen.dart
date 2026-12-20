import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Listings tab: approve new listings and remove bad ones.
class AdminListingsScreen extends StatefulWidget {
  const AdminListingsScreen({super.key});

  @override
  State<AdminListingsScreen> createState() => _AdminListingsScreenState();
}

class _AdminListingsScreenState extends State<AdminListingsScreen> {
  String _tab = 'Pending'; // matches the status of a property

  void _setStatus(Property property, String status) {
    // Later: update the listing in Cloud Firestore.
    setState(() => property.status = status);
  }

  @override
  Widget build(BuildContext context) {
    final shown = properties.where((property) => property.status == _tab).toList();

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
            child: shown.isEmpty
                ? const Center(child: Text('Nothing here.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [for (final property in shown) _listingCard(property)],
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
