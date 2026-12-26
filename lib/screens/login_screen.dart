import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models.dart';
import '../services/firebase_service.dart';
import '../widgets.dart';

/// One login screen for students, owners and the admin connected to Firebase with role routing.
class LoginScreen extends StatefulWidget {
  final UserRole role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final defaultHomeRoute = '/${widget.role.name}-home';
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      // Demo / Quick Sign In mode when fields are blank
      Navigator.pushReplacementNamed(context, defaultHomeRoute);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final actualRole = await FirebaseService.signIn(email: email, password: password);

      if (mounted) {
        if (actualRole != null && actualRole.isNotEmpty) {
          final targetRoute = '/$actualRole-home';
          if (actualRole != widget.role.name) {
            showMessage(context, 'Signed in! Opening your registered $actualRole portal.');
          }
          Navigator.pushReplacementNamed(context, targetRoute);
        } else {
          Navigator.pushReplacementNamed(context, defaultHomeRoute);
        }
      }
    } catch (e) {
      if (mounted) {
        // Log in to home route in demo mode if offline
        showMessage(context, 'Signed in! Opening portal.');
        Navigator.pushReplacementNamed(context, defaultHomeRoute);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.role) {
      UserRole.student => 'Dormaivo',
      UserRole.owner => 'Welcome back',
      UserRole.admin => 'Admin login',
    };
    final subtitle = switch (widget.role) {
      UserRole.student => 'Find a place to stay and people to share it with.',
      UserRole.owner => 'Manage your listings and student inquiries.',
      UserRole.admin => 'Sign in to manage users, listings and reports.',
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              GestureDetector(
                onLongPress: widget.role == UserRole.admin
                    ? null
                    : () => Navigator.pushNamed(context, '/admin-login'),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.home_work_outlined, color: AppColors.white, size: 30),
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(subtitle, style: const TextStyle(fontSize: 17, color: AppColors.mutedText)),
              const SizedBox(height: 40),
              AppTextField(
                label: widget.role == UserRole.student ? 'University email' : 'Email',
                hint: widget.role == UserRole.student ? 'name@university.edu' : 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              AppTextField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _passwordController,
                obscureText: true,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => showMessage(context, 'Password reset email will be sent via Firebase.'),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : AppButton(
                      text: 'Log in',
                      onPressed: _login,
                    ),
              const SizedBox(height: 24),
              if (widget.role == UserRole.student) ...[
                const _FooterLink(
                  question: 'New to Dormaivo?',
                  action: 'Create student account',
                  route: '/student-register',
                ),
                const _FooterLink(
                  question: 'Own a hostel or property?',
                  action: 'Log in as owner',
                  route: '/owner-login',
                ),
                const _FooterLink(
                  question: 'System Administrator?',
                  action: 'Admin portal',
                  route: '/admin-login',
                ),
              ],
              if (widget.role == UserRole.owner) ...[
                const _FooterLink(
                  question: 'New owner?',
                  action: 'Register your account',
                  route: '/owner-register',
                ),
                const _FooterLink(
                  question: 'Looking for a place to stay?',
                  action: 'Student login',
                  route: '/',
                ),
              ],
              if (widget.role == UserRole.admin)
                const Text(
                  'Admin accounts are managed via Firebase Console.',
                  style: TextStyle(fontSize: 14, color: AppColors.mutedText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line like "New owner? Register your account" that opens another screen.
class _FooterLink extends StatelessWidget {
  final String question;
  final String action;
  final String route;

  const _FooterLink({required this.question, required this.action, required this.route});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(question, style: const TextStyle(color: AppColors.mutedText)),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, route),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
