import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:screen_time/features/screen_time/presentations/pages/activity_page.dart';
import 'package:screen_time/features/screen_time/presentations/pages/admin_users_page.dart';
import 'package:screen_time/features/screen_time/presentations/pages/dashboard_page.dart';
import 'package:screen_time/features/screen_time/presentations/pages/settings_page.dart';

import 'home_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 1;

  bool isAdmin = false;

  @override
  void initState() {
    super.initState();

    _loadRole();
  }

  Future<void> _loadRole() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final role = doc.data()?['role'] ?? 'user';

    if (mounted) {
      setState(() {
        isAdmin = role == 'admin';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const DashboardPage(),
      const HomePage(),
      const ActivityPage(),

      /// 🔥 ADMIN PAGE
      if (isAdmin) const AdminUsersPage(),

      const SettingsPage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
        ),

        child: BottomNavigationBar(
          backgroundColor: const Color(0xFF111319),

          selectedItemColor: const Color(0xFF818CF8),

          unselectedItemColor: Colors.white54,

          type: BottomNavigationBarType.fixed,

          currentIndex: _currentIndex,

          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },

          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded),
              label: "Dashboard",
            ),

            const BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: "Statistics",
            ),

            const BottomNavigationBarItem(
              icon: Icon(Icons.directions_walk_rounded),
              label: "Activity",
            ),

            /// 🔥 ADMIN NAV
            if (isAdmin)
              const BottomNavigationBarItem(
                icon: Icon(Icons.admin_panel_settings_rounded),
                label: "Admin",
              ),

            const BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: "Settings",
            ),
          ],
        ),
      ),
    );
  }
}
