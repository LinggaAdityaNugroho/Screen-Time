import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/usage_provider.dart';
import '../organisms/usage_chart.dart';
import '../organisms/usage_list.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  String format(Duration d) {
    return "${d.inHours}h ${d.inMinutes % 60}m";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(usageListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Screen Time")),
      body: usageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (apps) {
          if (apps.isEmpty) {
            return const Center(child: Text("No usage data"));
          }

          Duration total = Duration();
          for (var app in apps) {
            total += app.usage;
          }

          final topApps = apps.take(5).toList();

          final chartData = topApps
              .map((e) => e.usage.inMinutes.toDouble())
              .toList();

          final chartLabels = topApps.map((e) {
            final name = e.appName;
            return name.length > 8 ? "${name.substring(0, 8)}…" : name;
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// TOTAL
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.access_time, color: Colors.white),
                      Text(
                        format(total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                /// CHART
                const Text(
                  "Top Apps",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 12),

                UsageChart(data: chartData, labels: chartLabels),

                const SizedBox(height: 24),

                /// LIST
                const Text(
                  "All Apps",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 12),

                const UsageList(),
              ],
            ),
          );
        },
      ),
    );
  }
}
