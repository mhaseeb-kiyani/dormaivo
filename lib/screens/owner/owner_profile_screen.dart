import 'package:flutter/material.dart';

import '../../dummy_data.dart';
import '../../widgets.dart';

/// Profile tab for property owners: edit account details and contact info.
class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key});

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _business;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: currentOwnerName);
    _phone = TextEditingController(text: '+92 300 9876543');
    _business = TextEditingController(text: 'Green Valley Accommodations');
    _email = TextEditingController(text: 'ahmed@example.com');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _business.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    showMessage(context, 'Owner profile updated successfully.');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Owner Profile',
            subtitle: 'Manage your personal and business details',
            trailing: LogoutButton(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Column(
                    children: [
                      Avatar(name: _name.text, size: 72),
                      const SizedBox(height: 8),
                      Text(
                        _name.text,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Verified Property Owner',
                        style: TextStyle(fontSize: 13, color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle('Personal Information'),
                AppTextField(label: 'Full Name', hint: 'Your name', controller: _name),
                AppTextField(
                  label: 'Phone Number',
                  hint: '+92 300 0000000',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                ),
                AppTextField(
                  label: 'Business / Hostel Brand Name',
                  hint: 'e.g. Green Valley Accommodations',
                  controller: _business,
                ),
                AppTextField(
                  label: 'Email Address',
                  hint: 'name@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                AppButton(text: 'Save Changes', onPressed: _save),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
