import 'package:app_usage/app_usage.dart';

class AppUsageService {
  Future<List<AppUsageInfo>> getUsage() async {
    try {
      final now = DateTime.now();

      final data = await AppUsage().getAppUsage(
        now.subtract(const Duration(days: 1)),
        now,
      );

      return data.where((app) {
        return app.usage.inMinutes > 1;
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
