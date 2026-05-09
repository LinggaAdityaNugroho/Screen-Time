import 'package:usage_stats/usage_stats.dart';

Future<bool> checkUsagePermission() async {
  bool granted = await UsageStats.checkUsagePermission() ?? false;
  if (!granted) {
    await UsageStats.grantUsagePermission();
    return false;
  }
  return true;
}
