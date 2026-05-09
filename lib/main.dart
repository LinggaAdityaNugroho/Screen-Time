import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'firebase_options.dart';

import './features/screen_time/presentations/pages/auth_page.dart';
import './features/screen_time/presentations/pages/dashboard_page.dart';
import './features/screen_time/presentations/pages/home_page.dart';
import './features/screen_time/presentations/pages/main_screen.dart';
import './features/screen_time/presentations/pages/onboarding_page.dart';
import './features/screen_time/presentations/pages/permission_page.dart';
import './features/screen_time/presentations/pages/splash_screen_page.dart';

import './features/screen_time/presentations/pages/admin_users_page.dart';

import './features/screen_time/data/services/notification_service.dart';
import './features/screen_time/data/services/background_task.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await NotificationService.initialize();

  await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

  await Workmanager().registerPeriodicTask(
    'screen-time-task',
    taskName,
    frequency: const Duration(minutes: 15),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      initialRoute: FirebaseAuth.instance.currentUser == null
          ? '/auth'
          : '/main',
      routes: {
        '/': (context) => const SplashScreenPage(),
        '/auth': (context) => const AuthPage(),
        '/main': (context) => const MainScreen(),
        '/home': (context) => const HomePage(),
        '/dashboard': (context) => const DashboardPage(),
        '/onboarding': (context) => const OnboardingPage(),
        '/permission': (context) => const PermissionPage(),
        '/admin': (context) => const AdminUsersPage(),
      },
    );
  }
}
