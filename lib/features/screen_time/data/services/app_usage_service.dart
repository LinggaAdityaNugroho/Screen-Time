import 'package:app_usage/app_usage.dart';

class AppUsageService {
  Future<List<AppUsageInfo>> getUsage() async {
    final now = DateTime.now();

    final startOfDay = DateTime(now.year, now.month, now.day);

    try {
      List<AppUsageInfo> infoList = await AppUsage().getAppUsage(
        startOfDay,
        now,
      );
      List<AppUsageInfo> filteredInfo = infoList.where((info) {
        return info.usage.inMinutes > 0;
      }).toList();

      filteredInfo.sort(
        (a, b) => b.usage.inSeconds.compareTo(a.usage.inSeconds),
      );

      return filteredInfo;
    } catch (e) {
      print("Error AppUsageService: $e");
      return [];
    }
  }

  Future<int> getTotalScreenTimeMinutes() async {
    final usage = await getUsage();
    int total = 0;
    for (var info in usage) {
      total += info.usage.inMinutes;
    }
    return total;
  }
}
