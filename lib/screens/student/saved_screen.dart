import 'package:flutter/material.dart';

import '../../dummy_data.dart';
import '../../widgets.dart';
import 'property_card.dart';

/// Saved tab: the places the student tapped the heart on.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  @override
  Widget build(BuildContext context) {
    final saved = properties.where((p) => p.isSaved && p.status == 'Approved').toList();

    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(title: 'Saved places', subtitle: '${saved.length} places you liked'),
          Expanded(
            child: saved.isEmpty
                ? const Center(child: Text('No saved places yet.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      for (final property in saved)
                        PropertyCard(
                          property: property,
                          showInquiryButton: true,
                          onChanged: () => setState(() {}),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
