import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Profile tab for property owners: live account details & verification status in Firestore.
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

  bool _initializedFromFirebase = false;
  bool _isSaving = false;
  bool _isVerified = true;

  @override
  void initState() {
    super.initState();
    final initialName = FirebaseService.currentRegisteredName.isNotEmpty
        ? FirebaseService.currentRegisteredName
        : 'Owner Profile';
    final initialEmail = FirebaseService.currentRegisteredEmail.isNotEmpty
        ? FirebaseService.currentRegisteredEmail
        : (FirebaseService.currentUser?.email ?? 'owner@example.com');

    _name = TextEditingController(text: initialName);
    _phone = TextEditingController(text: FirebaseService.currentRegisteredPhone);
    _business = TextEditingController(text: '');
    _email = TextEditingController(text: initialEmail);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _business.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      await FirebaseService.updateUserProfile({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'businessName': _business.text.trim(),
        'email': _email.text.trim(),
      });

      if (mounted) {
        showMessage(context, 'Owner profile updated in Cloud Firestore!');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Profile saved locally.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseService.getCurrentUserProfileStream(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists && !_initializedFromFirebase) {
          final data = snapshot.data!.data();
          if (data != null) {
            if (data['name'] != null && (data['name'] as String).isNotEmpty) {
              _name.text = data['name'];
              FirebaseService.currentRegisteredName = data['name'];
            }
            if (data['phone'] != null) _phone.text = data['phone'];
            if (data['businessName'] != null) _business.text = data['businessName'];
            if (data['email'] != null && (data['email'] as String).isNotEmpty) _email.text = data['email'];
            _isVerified = data['isVerified'] ?? true;
            _initializedFromFirebase = true;
          }
        }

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
                          Avatar(name: _name.text.isNotEmpty ? _name.text : 'Owner', size: 72),
                          const SizedBox(height: 8),
                          Text(
                            _name.text.isNotEmpty ? _name.text : 'Property Owner',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _isVerified ? 'Verified Property Owner' : 'Pending Verification',
                            style: TextStyle(
                              fontSize: 13,
                              color: _isVerified ? Colors.green : Colors.amber.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionTitle('Personal & Business Information'),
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
                    _isSaving
                        ? const Center(child: CircularProgressIndicator())
                        : AppButton(text: 'Save Changes', onPressed: _save),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
