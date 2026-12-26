import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';
import 'property_card.dart';

/// Saved tab: live places the student saved from Cloud Firestore.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(title: 'Saved places', subtitle: 'Places you liked'),
          Expanded(
            child: StreamBuilder<List<Property>>(
              stream: FirebaseService.getPropertiesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snapshot.data ?? [];
                final saved = all.where((p) => p.isSaved && p.status == 'Approved').toList();

                if (saved.isEmpty) {
                  return const Center(child: Text('No saved places yet. Tap the heart on a property!'));
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final property in saved)
                      PropertyCard(
                        property: property,
                        showInquiryButton: true,
                        onChanged: () => setState(() {}),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
