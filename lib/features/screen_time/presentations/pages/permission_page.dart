import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_usage/app_usage.dart';

class PermissionPage extends StatelessWidget {
  const PermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111319), // Dark mode UI
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 80),
            const Text(
              "Butuh Akses",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Beri izin berikut agar aplikasi bisa berjalan otomatis di latar belakang dan memantau statistik layar kamu.",
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 40),

            _permissionTile(
              icon: Icons.bar_chart_rounded,
              title: "Usage Access",
              subtitle: "Melihat durasi penggunaan aplikasi.",
            ),
            _permissionTile(
              icon: Icons.notifications_active_rounded,
              title: "Notifications",
              subtitle: "Mengirim peringatan batas waktu.",
            ),
            _permissionTile(
              icon: Icons.sync_lock_rounded,
              title: "Background Sync",
              subtitle: "Aktifkan 'Autostart' & 'No Restrictions'.",
            ),
            _permissionTile(
              icon: Icons.directions_walk_rounded,
              title: "Physical Activity",
              subtitle: "Menghitung langkah kaki.",
            ),

            const Spacer(),

            // Tips Box khusus Xiaomi
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF818CF8).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF818CF8).withOpacity(0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: Color(0xFF818CF8),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Tips: Cari 'Screen Time' lalu aktifkan Autostart pada halaman setting yang terbuka.",
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF818CF8),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () async {
                // 1. Request Izin Notifikasi & Activity
                await Permission.notification.request();
                await Permission.activityRecognition.request();

                try {
                  DateTime now = DateTime.now();
                  await AppUsage().getAppUsage(now, now);
                } catch (e) {
                  debugPrint("Mengarahkan ke Settings Usage Access");
                }

                // 4. Selesai, masuk ke Main/Dashboard
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/main');
                }
              },
              child: const Text(
                "GIVE PERMISSIONS",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E212A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF818CF8), size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
