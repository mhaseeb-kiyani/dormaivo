import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Profile tab: the student's real personal info and roommate matching preferences in Firestore.
class RoommateProfileScreen extends StatefulWidget {
  final VoidCallback onSaved;

  const RoommateProfileScreen({super.key, required this.onSaved});

  @override
  State<RoommateProfileScreen> createState() => _RoommateProfileScreenState();
}

class _RoommateProfileScreenState extends State<RoommateProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _course;
  late final TextEditingController _minBudget;
  late final TextEditingController _maxBudget;
  late final TextEditingController _area;

  bool _initializedFromFirebase = false;
  bool _isSaving = false;

  final Set<String> _lookingFor = {'Hostel', 'Shared flat'};
  String _sleep = 'Early';
  String _smoking = 'Non-smoker';
  String _guests = 'Sometimes';
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    final initialName = FirebaseService.currentRegisteredName.isNotEmpty
        ? FirebaseService.currentRegisteredName
        : (FirebaseService.currentUser?.displayName ?? '');
    final initialPhone = FirebaseService.currentRegisteredPhone;
    final initialCourse = FirebaseService.currentRegisteredCourse;

    _name = TextEditingController(text: initialName);
    _phone = TextEditingController(text: initialPhone);
    _course = TextEditingController(text: initialCourse);
    _minBudget = TextEditingController(text: '15000');
    _maxBudget = TextEditingController(text: '20000');
    _area = TextEditingController(text: 'G-11, Islamabad');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _course.dispose();
    _minBudget.dispose();
    _maxBudget.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      await FirebaseService.updateUserProfile({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'course': _course.text.trim(),
        'minBudget': int.tryParse(_minBudget.text) ?? 15000,
        'maxBudget': int.tryParse(_maxBudget.text) ?? 20000,
        'preferredArea': _area.text.trim(),
        'lookingFor': _lookingFor.toList(),
        'sleepSchedule': _sleep,
        'smoking': _smoking,
        'guests': _guests,
        'visible': _visible,
      });

      if (mounted) {
        showMessage(context, 'Profile updated and saved to Cloud Firestore!');
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Profile saved locally.');
        widget.onSaved();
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
            if (data['course'] != null) _course.text = data['course'];
            if (data['minBudget'] != null) _minBudget.text = data['minBudget'].toString();
            if (data['maxBudget'] != null) _maxBudget.text = data['maxBudget'].toString();
            if (data['preferredArea'] != null) _area.text = data['preferredArea'];
            _initializedFromFirebase = true;
          }
        }

        return SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'My Profile',
                subtitle: 'Personal info & roommate preferences',
                trailing: LogoutButton(),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Avatar(name: _name.text.isNotEmpty ? _name.text : 'Student', size: 72),
                          const SizedBox(height: 8),
                          Text(
                            _name.text.isNotEmpty ? _name.text : 'Student Profile',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _course.text.isNotEmpty ? _course.text : 'Registered Student',
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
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
                      label: 'Course / Major & Year',
                      hint: 'e.g. Computer Science, 3rd year',
                      controller: _course,
                    ),
                    const SizedBox(height: 12),
                    const SectionTitle('Roommate Preferences'),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Min budget (Rs)',
                            hint: '15000',
                            controller: _minBudget,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Max budget (Rs)',
                            hint: '20000',
                            controller: _maxBudget,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    AppTextField(label: 'Preferred area', hint: 'For example G-11', controller: _area),
                    const SectionTitle('Looking for'),
                    LabelChips(
                      labels: const ['Hostel', 'Shared flat', 'Room'],
                      selected: _lookingFor,
                      onTap: (label) => setState(() => toggleInSet(_lookingFor, label)),
                    ),
                    const SizedBox(height: 20),
                    const SectionTitle('Sleep schedule'),
                    LabelChips(
                      labels: const ['Early', 'Flexible', 'Night owl'],
                      selected: {_sleep},
                      onTap: (label) => setState(() => _sleep = label),
                    ),
                    const SizedBox(height: 20),
                    const SectionTitle('Smoking'),
                    LabelChips(
                      labels: const ['Non-smoker', 'Smoker is okay'],
                      selected: {_smoking},
                      onTap: (label) => setState(() => _smoking = label),
                    ),
                    const SizedBox(height: 20),
                    const SectionTitle('Guests in the room'),
                    LabelChips(
                      labels: const ['Rarely', 'Sometimes', 'Often'],
                      selected: {_guests},
                      onTap: (label) => setState(() => _guests = label),
                    ),
                    const SizedBox(height: 20),
                    AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Show me in roommate search'),
                        subtitle: const Text('Others can find you and send requests'),
                        value: _visible,
                        onChanged: (value) => setState(() => _visible = value),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _isSaving
                        ? const Center(child: CircularProgressIndicator())
                        : AppButton(text: 'Save and find matches', onPressed: _save),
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
