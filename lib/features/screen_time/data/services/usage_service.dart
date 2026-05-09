// usage_service.dart

import 'package:device_apps/device_apps.dart';
import 'package:intl/intl.dart';
import 'package:usage_stats/usage_stats.dart';

import '../models/app_usage_model.dart';

class UsageService {
  Future<List<AppUsageModel>> getUsageByDate(DateTime selectedDate) async {
    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      0,
      0,
      0,
    );

    final end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      23,
      59,
      59,
    );

    final installedApps = await DeviceApps.getInstalledApplications(
      includeAppIcons: false,
      includeSystemApps: false,
      onlyAppsWithLaunchIntent: false,
    );

    final Map<String, Application> appMap = {
      for (final app in installedApps) app.packageName: app,
    };

    final stats = await UsageStats.queryUsageStats(start, end);

    final Map<String, int> aggregatedMillis = {};

    /// 🔥 BLACKLIST PACKAGE
    final blacklist = [
      'android',
      'systemui',
      'launcher',
      'quicksearchbox',
      'permissioncontroller',
      'packageinstaller',
      'inputmethod',
      'settings',
      'wallpaper',
      'miui',
      'oneui',
      'coloros',
      'realme',
      'vivo',
      'oppo',
      'samsung',
      'huawei',
      'xiaomi',
      'com.google.android.gms',
      'com.google.android.gsf',
      'com.android.systemui',
      'com.android.launcher',
      'com.miui.home',
      'com.sec.android.app.launcher',
      'com.transsion',
      'com.infinix',
      'com.tecno',
      'com.mi.android.globallauncher',
    ];

    for (final item in stats) {
      final package = item.packageName ?? '';

      if (package.isEmpty) continue;

      /// 🔥 FILTER BLACKLIST
      bool isBlacklisted = blacklist.any(
        (keyword) => package.toLowerCase().contains(keyword),
      );

      if (isBlacklisted) continue;

      final millis = int.tryParse(item.totalTimeInForeground ?? '0') ?? 0;

      if (millis <= 0) continue;

      aggregatedMillis[package] = (aggregatedMillis[package] ?? 0) + millis;
    }

    List<AppUsageModel> result = [];

    for (final entry in aggregatedMillis.entries) {
      final app = appMap[entry.key];

      if (app == null) continue;

      final minutes = (entry.value / 1000 / 60).ceil();

      if (minutes <= 0) continue;

      result.add(
        AppUsageModel(
          appName: app.appName,
          packageName: entry.key,
          totalMinutes: minutes,
          openCount: 0,
          date: DateFormat('yyyy-MM-dd').format(selectedDate),
          icon: null,
        ),
      );
    }

    /// 🔥 SORT DESC
    result.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    return result.take(25).toList();
  }

  static String formatTime(int minutes) {
    if (minutes <= 0) return "0m";

    final h = minutes ~/ 60;
    final m = minutes % 60;

    if (h > 0) {
      return '${h}h ${m}m';
    }

    return '${m}m';
  }
}
