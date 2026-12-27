import 'dart:io';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Full details of one property with a photo gallery carousel & inquiry button.
class DetailsScreen extends StatefulWidget {
  final Property property;

  const DetailsScreen({super.key, required this.property});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Property get _property => widget.property;
  int _currentPhotoIndex = 0;

  Future<void> _toggleSaved() async {
    setState(() => _property.isSaved = !_property.isSaved);
    try {
      await FirebaseService.togglePropertySaved(_property.name, _property.isSaved);
      if (mounted) {
        showMessage(
          context,
          _property.isSaved ? 'Saved to your favorites!' : 'Removed from saved places.',
        );
      }
    } catch (_) {}
  }

  Future<void> _sendInquiry() async {
    final studentName = FirebaseService.currentRegisteredName.isNotEmpty
        ? FirebaseService.currentRegisteredName
        : 'Student';

    try {
      await FirebaseService.sendInquiry(
        propertyName: _property.name,
        ownerName: _property.ownerName,
        message: 'Hello, I am interested in ${_property.name}. Is it available?',
        studentName: studentName,
      );
      if (mounted) {
        showMessage(context, 'Inquiry sent successfully to the owner!');
      }
    } catch (e) {
      sendInquiry(_property);
      if (mounted) {
        showMessage(context, 'Inquiry sent successfully to the owner!');
      }
    }
  }

  void _report() {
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

  Widget _buildPhotoView(String photoPath, int index) {
    if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
      return Image.network(
        photoPath,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) => _fallbackPhoto(index),
      );
    }
    return Image.file(
      File(photoPath),
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (context, error, stackTrace) => _fallbackPhoto(index),
    );
  }

  Widget _fallbackPhoto(int index) {
    return Container(
      color: AppColors.lightTeal,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.apartment_rounded, size: 56, color: AppColors.darkTeal),
          const SizedBox(height: 6),
          Text(
            'Photo ${index + 1}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkTeal),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = _property.photos;

    return Scaffold(
      body: Column(
        children: [
          Stack(
            children: [
              // Photo Gallery Carousel
              SizedBox(
                height: 260,
                width: double.infinity,
                child: photos.isEmpty
                    ? _fallbackPhoto(0)
                    : PageView.builder(
                        itemCount: photos.length,
                        onPageChanged: (index) => setState(() => _currentPhotoIndex = index),
                        itemBuilder: (context, index) {
                          return _buildPhotoView(photos[index], index);
                        },
                      ),
              ),

              // Page Counter Badge (e.g. 1 / 3)
              if (photos.isNotEmpty)
                Positioned(
                  bottom: 12,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_currentPhotoIndex + 1} / ${photos.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              // Back & Favorite Overlay Buttons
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
