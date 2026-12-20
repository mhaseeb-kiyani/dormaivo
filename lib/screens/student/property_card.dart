import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';
import 'details_screen.dart';

/// A property in a list. Used on the Search and Saved screens.
/// onChanged tells the screen to redraw after the heart is tapped.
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
    onChanged(); // the heart may have changed on the details screen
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
                PhotoBox(type: property.type, size: 96),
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
                            onPressed: () {
                              property.isSaved = !property.isSaved;
                              onChanged();
                            },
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
                  onPressed: () {
                    sendInquiry(property);
                    showMessage(context, 'Inquiry sent to the owner');
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
