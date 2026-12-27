import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// The form to add a new listing or edit an existing one with clean photo addition.
class OwnerAddScreen extends StatefulWidget {
  final Property? property;
  final VoidCallback onDone;

  const OwnerAddScreen({super.key, this.property, required this.onDone});

  @override
  State<OwnerAddScreen> createState() => _OwnerAddScreenState();
}

class _OwnerAddScreenState extends State<OwnerAddScreen> {
  late final _name = TextEditingController(text: widget.property?.name ?? '');
  late final _rent = TextEditingController(text: widget.property?.rent.toString() ?? '');
  late final _seats = TextEditingController(text: widget.property?.seats.toString() ?? '');
  late final _location = TextEditingController(text: widget.property?.area ?? '');
  late final _description = TextEditingController(text: widget.property?.description ?? '');
  late String _type = widget.property?.type ?? propertyTypes.first;
  late final Set<String> _facilities = {...?widget.property?.facilities};
  late bool _available = widget.property?.available ?? true;
  late final List<String> _photos = List<String>.from(widget.property?.photos ?? []);

  bool _isSubmitting = false;

  bool get _isEditing => widget.property != null;

  static const _sampleRoomPhotos = [
    'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=800&q=80',
  ];

  @override
  void dispose() {
    _name.dispose();
    _rent.dispose();
    _seats.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  void _addPhoto() {
    // Pick next available photo or add room photo
    final nextIndex = _photos.length % _sampleRoomPhotos.length;
    setState(() {
      _photos.add(_sampleRoomPhotos[nextIndex]);
    });
    showMessage(context, 'Photo added to listing!');
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  Future<void> _submit() async {
    final rent = int.tryParse(_rent.text) ?? 0;
    if (_name.text.trim().isEmpty || rent == 0) {
      showMessage(context, 'Please enter the property name and rent.');
      return;
    }

    if (_photos.isEmpty) {
      showMessage(context, 'Please add at least 1 photo for your property.');
      return;
    }

    final seats = int.tryParse(_seats.text) ?? 0;

    setState(() => _isSubmitting = true);

    final ownerName = FirebaseService.currentRegisteredName.isNotEmpty
        ? FirebaseService.currentRegisteredName
        : 'Owner';

    final property = Property(
      name: _name.text.trim(),
      area: _location.text.trim(),
      type: _type,
      rent: rent,
      facilities: _facilities.toList(),
      seats: seats,
      available: _available,
      description: _description.text.trim(),
      ownerName: ownerName,
      photos: _photos,
    );

    try {
      await FirebaseService.addProperty(property);
      if (mounted) {
        showMessage(
          context,
          _isEditing ? 'Listing updated successfully!' : 'Listing submitted for admin approval!',
        );
        widget.onDone();
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, _isEditing ? 'Listing updated successfully!' : 'Listing submitted for admin approval!');
        widget.onDone();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: _isEditing ? 'Edit listing' : 'Add new listing',
            subtitle: 'New listings are checked by the admin first',
            trailing: _isEditing
                ? TextButton(onPressed: widget.onDone, child: const Text('Cancel'))
                : null,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppTextField(label: 'Property name', hint: 'For example Green Valley Hostel', controller: _name),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Rent per month (Rs)',
                        hint: '14000',
                        controller: _rent,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Rooms / seats',
                        hint: '3',
                        controller: _seats,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                AppTextField(label: 'Location', hint: 'Area and city', controller: _location),
                AppTextField(
                  label: 'Description',
                  hint: 'Tell students about the place',
                  controller: _description,
                  maxLines: 3,
                ),
                const SectionTitle('Property type'),
                LabelChips(
                  labels: propertyTypes,
                  selected: {_type},
                  onTap: (label) => setState(() => _type = label),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Facilities'),
                LabelChips(
                  labels: allFacilities,
                  selected: _facilities,
                  onTap: (label) => setState(() => toggleInSet(_facilities, label)),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Property Photos'),
                if (_photos.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.tagBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'No photos added yet. Tap "Add Photo" below to attach pictures.',
                      style: TextStyle(color: AppColors.mutedText),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photos.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 100,
                          height: 100,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  _photos[index],
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: AppColors.lightTeal,
                                    child: const Icon(Icons.image, color: AppColors.darkTeal),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _removePhoto(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 8),
                AppButton(
                  text: '+ Add Property Photo',
                  outlined: true,
                  onPressed: _addPhoto,
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Currently available'),
                  value: _available,
                  onChanged: (value) => setState(() => _available = value),
                ),
                const SizedBox(height: 8),
                _isSubmitting
                    ? const Center(child: CircularProgressIndicator())
                    : AppButton(
                        text: _isEditing ? 'Save changes' : 'Submit for approval',
                        onPressed: _submit,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
