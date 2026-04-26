import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_usage/app_usage.dart';
import 'package:screen_time/core/services/notification_service.dart';
import '../../data/services/app_usage_service.dart';

final appUsageServiceProvider = Provider((ref) {
  return AppUsageService();
});

final usageListProvider = FutureProvider<List<AppUsageInfo>>((ref) async {
  final service = ref.read(appUsageServiceProvider);
  final data = await service.getUsage();

  for (var app in data) {
    if (app.usage.inHours >= 2) {
      NotificationService.showLimitWarning(app.packageName);
    }
  }

  return data;
});
