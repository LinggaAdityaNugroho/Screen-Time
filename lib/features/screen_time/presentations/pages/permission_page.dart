import 'package:flutter/material.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_usage/app_usage.dart';

import '../molecules/permission_tile.dart';
import '../atoms/primary_button.dart';
import 'home_page.dart';

class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key});

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage> {
  bool usageGranted = false;
  bool notifGranted = false;

  @override
  void initState() {
    super.initState();
    checkPermissions();
  }

  Future<void> checkPermissions() async {
    final notif = await Permission.notification.status;

    bool usage = true;
    try {
      await AppUsage().getAppUsage(
        DateTime.now().subtract(const Duration(minutes: 1)),
        DateTime.now(),
      );
    } catch (_) {
      usage = false;
    }

    setState(() {
      notifGranted = notif.isGranted;
      usageGranted = usage;
    });
  }

  void openUsageSettings() {
    const intent = AndroidIntent(
      action: 'android.settings.USAGE_ACCESS_SETTINGS',
    );
    intent.launch();
  }

  Future<void> requestNotif() async {
    await Permission.notification.request();
    checkPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Permissions")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            PermissionTile(
              icon: Icons.bar_chart,
              title: "Usage Access",
              desc: "Required to track app usage",
              granted: usageGranted,
              onTap: openUsageSettings,
            ),

            const SizedBox(height: 12),

            PermissionTile(
              icon: Icons.notifications,
              title: "Notifications",
              desc: "Get usage alerts",
              granted: notifGranted,
              onTap: requestNotif,
            ),

            const Spacer(),

            PrimaryButton(
              label: "Continue",
              onPressed: usageGranted
                  ? () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      );
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
