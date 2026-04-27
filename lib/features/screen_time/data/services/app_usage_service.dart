import 'package:app_usage/app_usage.dart';

class AppUsageService {
  Future<List<AppUsageInfo>> getUsage() async {
    final now = DateTime.now();

    final startOfDay = DateTime(now.year, now.month, now.day);

    try {
      final info = await AppUsage().getAppUsage(startOfDay, now);

      return info;
    } catch (e) {
      return [];
    }
  }
}
