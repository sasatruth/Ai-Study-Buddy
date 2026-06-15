import 'package:ai_study_buddy/firebase_options.dart';
import 'package:ai_study_buddy/providers/progress_provider.dart';
import 'package:ai_study_buddy/providers/studycon_provider.dart';
import 'package:ai_study_buddy/providers/theme_provider.dart';
import 'package:ai_study_buddy/providers/timer_provider.dart';
import 'package:ai_study_buddy/screens/admin/admin_dashboard_screen.dart';
import 'package:ai_study_buddy/screens/auth/login_screen.dart';
import 'package:ai_study_buddy/screens/auth/register_screen.dart';
import 'package:ai_study_buddy/screens/user/main_user_screen.dart';
import 'package:ai_study_buddy/screens/user/timer/timer_screen.dart';
import 'package:ai_study_buddy/services/auth_service.dart';
import 'package:ai_study_buddy/utils/app_snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => StudyconProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProviderApp()),
      ],
      child: const AiStudyBuddyApp(),
    ),
  );
}

class AiStudyBuddyApp extends StatelessWidget {
  const AiStudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProviderApp>();

    return MaterialApp(
      title: 'AI Study Buddy',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: AppSnackbar.messengerKey,
      theme: themeProvider.themeData,
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const MainUserScreen(),
        '/admin': (_) => const AdminDashboardScreen(),
        '/timer': (_) => const TimerScreen(),
      },
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<String?> _getRole(String uid) async {
    return await AuthService().getUserRole(uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        final user = snapshot.data!;

        return FutureBuilder<String?>(
          future: _getRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final role = roleSnapshot.data;

            if (role == 'admin') {
              return const AdminDashboardScreen();
            }

            return const MainUserScreen();
          },
        );
      },
    );
  }
}