import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_usage/app_usage.dart';
import '../../data/services/app_usage_service.dart';

final appUsageServiceProvider = Provider((ref) => AppUsageService());

// 🔥 Provider untuk List Aplikasi Hari Ini (Data Real)
final usageListProvider = FutureProvider<List<AppUsageInfo>>((ref) async {
  final service = ref.read(appUsageServiceProvider);
  final data = await service.getUsage();
  data.sort((a, b) => b.usage.inMinutes.compareTo(a.usage.inMinutes));
  return data;
});

final weeklyUsageProvider = FutureProvider<List<double>>((ref) async {
  final service = ref.read(appUsageServiceProvider);
  List<double> weeklyMinutes = List.filled(7, 0.0);

  DateTime now = DateTime.now();

  DateTime mondayThisWeek = now.subtract(Duration(days: now.weekday - 1));
  DateTime startOfMonday = DateTime(
    mondayThisWeek.year,
    mondayThisWeek.month,
    mondayThisWeek.day,
  );

  for (int i = 0; i < now.weekday; i++) {
    DateTime start = startOfMonday.add(Duration(days: i));

    DateTime end = (i == now.weekday - 1)
        ? now
        : DateTime(start.year, start.month, start.day, 23, 59);

    try {
      final info = await AppUsage().getAppUsage(start, end);
      double totalDayMinutes = 0;
      for (var app in info) {
        totalDayMinutes += app.usage.inMinutes.toDouble();
      }
      weeklyMinutes[i] = totalDayMinutes;
    } catch (e) {
      weeklyMinutes[i] = 0;
    }
  }
  return weeklyMinutes;
});
