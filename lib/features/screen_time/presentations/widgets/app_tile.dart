import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart'; // 🔥 Pastikan package ini ada

import '../../data/models/app_usage_model.dart';
import '../../data/services/usage_service.dart';
import '../pages/app_detail_page.dart';

class AppTile extends StatelessWidget {
  final AppUsageModel app;

  const AppTile({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AppDetailPage(app: app)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            /// 🔥 ICON DENGAN FUTUREBUILDER
            FutureBuilder(
              future: DeviceApps.getApp(
                app.packageName,
                true,
              ), // Ambil data app + icon
              builder: (context, snapshot) {
                Widget iconWidget = const Icon(
                  Icons.apps,
                  color: Colors.white38,
                );

                if (snapshot.hasData && snapshot.data is ApplicationWithIcon) {
                  final appWithIcon = snapshot.data as ApplicationWithIcon;
                  iconWidget = Image.memory(
                    appWithIcon.icon,
                    fit: BoxFit.cover,
                  );
                }

                return Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: iconWidget,
                  ),
                );
              },
            ),

            const SizedBox(width: 14),

            /// APP INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app.packageName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            /// RIGHT SECTION
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  UsageService.formatTime(app.totalMinutes),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF818CF8).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Detail',
                        style: TextStyle(
                          color: Color(0xFF818CF8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: Color(0xFF818CF8),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
