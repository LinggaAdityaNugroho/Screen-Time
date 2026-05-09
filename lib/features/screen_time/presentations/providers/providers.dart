// providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_usage_model.dart';
import '../../data/services/firebase_service.dart';
import '../../data/services/usage_service.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

final usageServiceProvider = Provider<UsageService>((ref) {
  return UsageService();
});

/// 🔥 DATE PICKER
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 🔥 LOCAL DEVICE USAGE
final usageListProvider = FutureProvider<List<AppUsageModel>>((ref) async {
  return ref.read(usageServiceProvider).getUsageByDate(DateTime.now());
});

/// 🔥 FIREBASE APPS BY DATE
final todayAppsProvider = FutureProvider<List<AppUsageModel>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);

  final apps = await ref
      .read(firebaseServiceProvider)
      .getAppsByDate(selectedDate);

  apps.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

  return apps;
});

/// 🔥 WEEKLY CHART
final weeklyUsageProvider = FutureProvider<List<double>>((ref) async {
  return ref.read(firebaseServiceProvider).getWeeklyUsage();
});
