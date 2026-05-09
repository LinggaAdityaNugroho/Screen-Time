import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/firebase_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final FirebaseService _service = FirebaseService();

  bool notificationEnabled = true;

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E212A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Logout", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure want to logout?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white38),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF87171),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () async {
              await _service.signOut();

              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/auth',
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _openUsagePermission() async {
    await openAppSettings();
  }

  Future<void> _openNotificationPermission() async {
    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            /// ================= PROFILE =================
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: const Color(0xFF1E212A),
                borderRadius: BorderRadius.circular(28),
              ),

              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF818CF8), Color(0xFF6366F1)],
                      ),

                      borderRadius: BorderRadius.circular(22),
                    ),

                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          user?.displayName ?? "User",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          user?.email ?? "-",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            /// ================= APP SETTINGS =================
            const Text(
              "App Settings",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 15),

            _settingsCard(
              children: [
                _tile(
                  icon: Icons.bar_chart_rounded,
                  title: "Usage Access Permission",
                  subtitle: "Required to track screen time",
                  onTap: _openUsagePermission,
                ),

                _divider(),

                SwitchListTile(
                  value: notificationEnabled,
                  activeColor: const Color(0xFF818CF8),

                  onChanged: (v) {
                    setState(() {
                      notificationEnabled = v;
                    });
                  },

                  contentPadding: EdgeInsets.zero,

                  secondary: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white70,
                  ),

                  title: const Text(
                    "Daily Reminder",
                    style: TextStyle(color: Colors.white),
                  ),

                  subtitle: const Text(
                    "Get reminder about your usage",
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ),

                _divider(),

                _tile(
                  icon: Icons.notifications_none_rounded,
                  title: "Notification Settings",
                  subtitle: "Manage app notifications",
                  onTap: _openNotificationPermission,
                ),
              ],
            ),

            const SizedBox(height: 40),

            /// ================= LOGOUT =================
            SizedBox(
              width: double.infinity,
              height: 58,

              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E212A),
                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),

                onPressed: _logout,

                icon: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFF87171),
                ),

                label: const Text(
                  "Logout",
                  style: TextStyle(
                    color: Color(0xFFF87171),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () async {
                await NotificationService.showNotification(
                  title: "Screen Time",
                  body: "You've used Instagram for 2 hours today",
                );
              },

              child: const Text("Test Notification"),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= UI =================

  Widget _settingsCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: const Color(0xFF1E212A),
        borderRadius: BorderRadius.circular(26),
      ),

      child: Column(children: children),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,

      contentPadding: EdgeInsets.zero,

      leading: Container(
        width: 42,
        height: 42,

        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
        ),

        child: Icon(icon, color: Colors.white70, size: 22),
      ),

      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),

      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),

        child: Text(
          subtitle,
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ),

      trailing:
          trailing ??
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white24,
            size: 15,
          ),
    );
  }

  Widget _divider() {
    return Divider(color: Colors.white.withOpacity(0.05), height: 20);
  }
}
