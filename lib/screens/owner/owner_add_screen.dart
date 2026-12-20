import 'package:flutter/material.dart';

import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';

/// The form to add a new listing, or to edit an existing one.
/// Pass a property to edit it. onDone is called after saving or cancelling.
class OwnerAddScreen extends StatefulWidget {
  final Property? property;
  final VoidCallback onDone;

  const OwnerAddScreen({super.key, this.property, required this.onDone});

  @override
  State<OwnerAddScreen> createState() => _OwnerAddScreenState();
}

class _OwnerAddScreenState extends State<OwnerAddScreen> {
  // When editing, the form starts with the property's current values.
  late final _name = TextEditingController(text: widget.property?.name ?? '');
  late final _rent = TextEditingController(text: widget.property?.rent.toString() ?? '');
  late final _seats = TextEditingController(text: widget.property?.seats.toString() ?? '');
  late final _location = TextEditingController(text: widget.property?.area ?? '');
  late final _description = TextEditingController(text: widget.property?.description ?? '');
  late String _type = widget.property?.type ?? propertyTypes.first;
  late final Set<String> _facilities = {...?widget.property?.facilities};
  late bool _available = widget.property?.available ?? true;

  bool get _isEditing => widget.property != null;

  @override
  void dispose() {
    _name.dispose();
    _rent.dispose();
    _seats.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    final rent = int.tryParse(_rent.text) ?? 0;
    if (_name.text.trim().isEmpty || rent == 0) {
      showMessage(context, 'Please enter the property name and rent.');
      return;
    }
    final seats = int.tryParse(_seats.text) ?? 0;

    // Later: save to Cloud Firestore here, and upload the photos to Firebase Storage.
    final property = widget.property;
    if (property == null) {
      properties.add(
        Property(
          name: _name.text.trim(),
          area: _location.text.trim(),
          type: _type,
          rent: rent,
          facilities: _facilities.toList(),
          seats: seats,
          available: _available,
          description: _description.text.trim(),
          ownerName: currentOwnerName,
        ),
      );
    } else {
      property.name = _name.text.trim();
      property.area = _location.text.trim();
      property.type = _type;
      property.rent = rent;
      property.facilities = _facilities.toList();
      property.seats = seats;
      property.available = _available;
      property.description = _description.text.trim();
    }

    showMessage(context, _isEditing ? 'Listing updated' : 'Listing sent to the admin for approval');
    widget.onDone();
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
                AppButton(
                  text: 'Add photos',
                  outlined: true,
                  onPressed: () => showMessage(context, 'Photo upload will work after Firebase Storage is added.'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Currently available'),
                  value: _available,
                  onChanged: (value) => setState(() => _available = value),
                ),
                const SizedBox(height: 8),
                AppButton(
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
