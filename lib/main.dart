import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/owner/owner_shell.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/student/student_shell.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await FirebaseService.seedSamplePropertiesToFirestore();
  } catch (e) {
    debugPrint('Firebase initialization pending configuration: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dormaivo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Every screen the app can open. '/' is the splash screen.
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(role: UserRole.student),
        '/owner-login': (context) => const LoginScreen(role: UserRole.owner),
        '/admin-login': (context) => const LoginScreen(role: UserRole.admin),
        '/student-register': (context) => const RegisterScreen(role: UserRole.student),
        '/owner-register': (context) => const RegisterScreen(role: UserRole.owner),
        '/student-home': (context) => const StudentShell(),
        '/owner-home': (context) => const OwnerShell(),
        '/admin-home': (context) => const AdminShell(),
      },
    );
  }
}
