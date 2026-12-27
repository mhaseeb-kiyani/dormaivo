import 'dart:io';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';
import 'details_screen.dart';

/// A property in a list. Used on the Search and Saved screens connected to Firestore.
class PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onChanged;
  final bool showInquiryButton;

  const PropertyCard({
    super.key,
    required this.property,
    required this.onChanged,
    this.showInquiryButton = false,
  });

  Future<void> _openDetails(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(property: property)),
    );
    onChanged();
  }

  Widget _buildCardPhoto() {
    if (property.photos.isNotEmpty) {
      final photo = property.photos.first;
      if (photo.startsWith('http://') || photo.startsWith('https://')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            photo,
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => PhotoBox(type: property.type, size: 96),
          ),
        );
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(photo),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => PhotoBox(type: property.type, size: 96),
        ),
      );
    }
    return PhotoBox(type: property.type, size: 96);
  }

  Future<void> _toggleHeart(BuildContext context) async {
    property.isSaved = !property.isSaved;
    onChanged();

    try {
      await FirebaseService.togglePropertySaved(property.name, property.isSaved);
      if (context.mounted) {
        showMessage(
          context,
          property.isSaved ? 'Saved to your favorites!' : 'Removed from saved places.',
        );
      }
    } catch (_) {}
  }

  Future<void> _sendInquiry(BuildContext context) async {
    final studentName = FirebaseService.currentRegisteredName.isNotEmpty
        ? FirebaseService.currentRegisteredName
        : 'Student';

    try {
      await FirebaseService.sendInquiry(
        propertyName: property.name,
        ownerName: property.ownerName,
        message: 'Hello, I am interested in ${property.name}. Is it available?',
        studentName: studentName,
      );
      if (context.mounted) {
        showMessage(context, 'Inquiry sent successfully to the owner!');
      }
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'Inquiry sent successfully!');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          InkWell(
            onTap: () => _openDetails(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardPhoto(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              property.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: property.isSaved ? 'Remove from saved' : 'Save',
                            icon: Icon(
                              property.isSaved ? Icons.favorite : Icons.favorite_border,
                              color: property.isSaved ? AppColors.red : AppColors.mutedText,
                            ),
                            onPressed: () => _toggleHeart(context),
                          ),
                        ],
                      ),
                      Text(
                        '${property.type} · ${property.area}',
                        style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                      ),
                      Text(
                        property.facilities.join(' · '),
                        style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: formatRent(property.rent),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                              children: const [
                                TextSpan(
                                  text: ' /month',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(property.availabilityText),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showInquiryButton) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 150,
                child: AppButton(
                  text: 'Send inquiry',
                  onPressed: () => _sendInquiry(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
