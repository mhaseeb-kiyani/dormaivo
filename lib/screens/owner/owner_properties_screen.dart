import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';
import 'owner_add_screen.dart';

/// Properties tab: all listings of the logged-in owner.
class OwnerPropertiesScreen extends StatefulWidget {
  const OwnerPropertiesScreen({super.key});

  @override
  State<OwnerPropertiesScreen> createState() => _OwnerPropertiesScreenState();
}

class _OwnerPropertiesScreenState extends State<OwnerPropertiesScreen> {
  Future<void> _edit(Property property) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (pageContext) => Scaffold(
          body: OwnerAddScreen(
            property: property,
            onDone: () => Navigator.pop(pageContext),
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _delete(Property property) async {
    final confirmed = await confirmDelete(context, 'Delete "${property.name}"?');
    if (confirmed && mounted) {
      // Later: delete it from Cloud Firestore too.
      setState(() => properties.remove(property));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mine = properties.where((p) => p.ownerName == currentOwnerName).toList();

    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'My properties',
            subtitle: '${mine.length} listings',
            trailing: const LogoutButton(),
          ),
          Expanded(
            child: mine.isEmpty
                ? const Center(child: Text('You have no listings yet.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [for (final property in mine) _propertyCard(property)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _propertyCard(Property property) {
    return AppCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoBox(type: property.type, size: 84),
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
                    const SizedBox(height: 4),
                    Text(
                      formatRent(property.rent),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusChip(property.status),
                        const SizedBox(width: 8),
                        StatusChip(property.availabilityText),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(text: 'Edit', outlined: true, onPressed: () => _edit(property)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Delete',
                  outlined: true,
                  color: AppColors.red,
                  onPressed: () => _delete(property),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
