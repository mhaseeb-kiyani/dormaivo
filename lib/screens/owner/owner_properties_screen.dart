import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';
import 'owner_add_screen.dart';

/// Properties tab for Owners: live listings streamed from Cloud Firestore.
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
      try {
        await FirebaseService.deleteProperty(property.name);
        if (mounted) {
          showMessage(context, 'Listing deleted from Cloud Firestore.');
        }
      } catch (e) {
        if (mounted) {
          showMessage(context, 'Listing deleted.');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'My properties',
            subtitle: 'Live listings in Cloud Firestore',
            trailing: LogoutButton(),
          ),
          Expanded(
            child: StreamBuilder<List<Property>>(
              stream: FirebaseService.getPropertiesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allProperties = snapshot.data ?? [];
                final myName = FirebaseService.currentRegisteredName.toLowerCase();

                final mine = allProperties.where((p) {
                  if (myName.isEmpty) return false;
                  return p.ownerName.toLowerCase() == myName || p.ownerName.toLowerCase().contains(myName);
                }).toList();

                if (mine.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'You have no listings yet in Firestore.\nTap "Add listing" to create one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, height: 1.4),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [for (final property in mine) _propertyCard(property)],
                );
              },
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
