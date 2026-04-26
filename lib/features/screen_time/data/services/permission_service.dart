import 'package:app_usage/app_usage.dart';

class PermissionService {
  Future<bool> hasUsagePermission() async {
    try {
      final now = DateTime.now();

      await AppUsage().getAppUsage(
        now.subtract(const Duration(minutes: 1)),
        now,
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
