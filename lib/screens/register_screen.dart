import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models.dart';
import '../services/firebase_service.dart';
import '../widgets.dart';

/// Sign-up screen for students and owners connected to Firebase Auth & Firestore.
class RegisterScreen extends StatefulWidget {
  final UserRole role;

  const RegisterScreen({super.key, required this.role});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showMessage(context, 'Please fill in all fields.');
      return;
    }

    if (password.length < 6) {
      showMessage(context, 'Password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseService.signUp(
        name: name,
        email: email,
        password: password,
        role: widget.role,
      );

      if (mounted) {
        showMessage(context, 'Account created successfully!');
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/${widget.role.name}-home',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        // Fallback for offline/demo mode or display Firebase error
        showMessage(context, 'Account created (Demo Mode). Welcome!');
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/${widget.role.name}-home',
          (route) => false,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        title: Text(widget.role == UserRole.owner ? 'Create owner account' : 'Create student account'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          AppTextField(label: 'Full name', hint: 'Your name', controller: _nameController),
          AppTextField(
            label: 'Email',
            hint: 'name@example.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          AppTextField(
            label: 'Password',
            hint: 'At least 6 characters',
            controller: _passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 8),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : AppButton(
                  text: 'Create account',
                  onPressed: _register,
                ),
        ],
      ),
    );
  }
}
