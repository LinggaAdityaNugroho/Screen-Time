// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../data/services/usage_service.dart';

// final usageServiceProvider = Provider((ref) => UsageService());

// final usageListProvider = FutureProvider((ref) async {
//   final service = ref.read(usageServiceProvider);
//   final data = await service.getTodayUsage();

//   // filter biar rapi (optional)
//   data.sort((a, b) => b.usage.compareTo(a.usage));

//   return data.take(10).toList(); // top 10 apps
// });
