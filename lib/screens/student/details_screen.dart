import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Full details of one property, with a button to send an inquiry.
class DetailsScreen extends StatefulWidget {
  final Property property;

  const DetailsScreen({super.key, required this.property});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Property get _property => widget.property;

  void _toggleSaved() {
    setState(() => _property.isSaved = !_property.isSaved);
  }

  void _sendInquiry() {
    sendInquiry(_property);
    showMessage(context, 'Inquiry sent to the owner');
  }

  void _report() {
    // Later: save the report in Cloud Firestore.
    reports.insert(
      0,
      Report(
        type: 'Listing report',
        title: _property.name,
        details: 'Reported by a student.',
        time: 'Just now',
      ),
    );
    showMessage(context, 'Thank you. The admin will review this listing.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Stack(
            children: [
              // Later: show the property photos here.
              Container(
                height: 240,
                width: double.infinity,
                alignment: Alignment.center,
                color: AppColors.lightTeal,
                child: const Icon(Icons.image_outlined, size: 56, color: AppColors.mutedText),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _RoundButton(
                        icon: Icons.arrow_back,
                        tooltip: 'Back',
                        onPressed: () => Navigator.pop(context),
                      ),
                      _RoundButton(
                        icon: _property.isSaved ? Icons.favorite : Icons.favorite_border,
                        iconColor: _property.isSaved ? AppColors.red : AppColors.text,
                        tooltip: _property.isSaved ? 'Remove from saved' : 'Save',
                        onPressed: _toggleSaved,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const StatusChip('Approved listing'),
                    const SizedBox(width: 8),
                    StatusChip(_property.availabilityText),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _property.name,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_property.type} · ${_property.area}',
                  style: const TextStyle(fontSize: 14, color: AppColors.mutedText),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Facilities'),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final facility in _property.facilities)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(facility),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionTitle('About'),
                Text(
                  _property.description,
                  style: const TextStyle(color: AppColors.mutedText, height: 1.4),
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: Row(
                    children: [
                      Avatar(name: _property.ownerName, size: 40),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _property.ownerName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text(
                            'Property owner',
                            style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _report,
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Report this listing'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatRent(_property.rent),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    'per month',
                    style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(child: AppButton(text: 'Send inquiry', onPressed: _sendInquiry)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white round button that sits on top of the photo.
class _RoundButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String tooltip;
  final VoidCallback onPressed;

  const _RoundButton({
    required this.icon,
    this.iconColor,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: AppColors.white,
      child: IconButton(
        icon: Icon(icon, color: iconColor),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
