import 'package:shared_preferences/shared_preferences.dart';
import 'package:usage_stats/usage_stats.dart';
import 'package:workmanager/workmanager.dart';

import './notification_service.dart';

const String taskName = "screenTimeTask";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final now = DateTime.now();

    final start = DateTime(now.year, now.month, now.day, 0, 0, 0);

    final stats = await UsageStats.queryUsageStats(start, now);

    final prefs = await SharedPreferences.getInstance();

    for (final item in stats) {
      final package = item.packageName ?? '';

      if (package.isEmpty) continue;

      if (package.contains('android') || package.contains('systemui')) {
        continue;
      }

      final millis = int.tryParse(item.totalTimeInForeground ?? '0') ?? 0;

      final minutes = millis ~/ 1000 ~/ 60;

      if (minutes < 30) continue;

      final lastNotified = prefs.getInt('notif_$package') ?? 0;

      /// notif tiap 30 menit
      if (minutes >= lastNotified + 30) {
        await NotificationService.showNotification(
          title: "Screen Time Warning",
          body: "You already used $package for ${minutes} minutes today",
        );

        await prefs.setInt('notif_$package', minutes);
      }
    }

    return Future.value(true);
  });
}
