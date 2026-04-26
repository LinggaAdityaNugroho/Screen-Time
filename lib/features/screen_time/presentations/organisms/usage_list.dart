import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/usage_provider.dart';
import '../molecules/app_usage_item.dart';

class UsageList extends ConsumerWidget {
  const UsageList({super.key});

  String format(Duration d) {
    return "${d.inHours}h ${d.inMinutes % 60}m";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(usageListProvider);

    return usageAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text("Error: $e"),
      data: (apps) {
        return Column(
          children: apps.map((app) {
            return AppUsageItem(
              appName: app.appName,
              duration: format(app.usage),
              packageName: app.packageName,
              isOverlimit: app.usage.inHours >= 2,
            );
          }).toList(),
        );
      },
    );
  }
}
