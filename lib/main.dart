import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_usage/app_usage.dart';

import './features/screen_time/presentations/pages/home_page.dart';
import './features/screen_time/presentations/pages/onboarding_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? hasPermission;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    try {
      final now = DateTime.now();

      final result = await AppUsage().getAppUsage(
        now.subtract(const Duration(minutes: 1)),
        now,
      );

      if (result.isEmpty) {
        hasPermission = false;
      } else {
        hasPermission = true;
      }
    } catch (_) {
      hasPermission = false;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    /// loading state
    if (hasPermission == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      /// ROUTING LOGIC
      home: hasPermission! ? const HomePage() : const OnboardingPage(),
    );
  }
}
