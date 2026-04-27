import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/usage_provider.dart';
import '../organisms/usage_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> _getWeekLabels() {
    return ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  }

  @override
  Widget build(BuildContext context) {
    final labels = _getWeekLabels();

    return Scaffold(
      backgroundColor: const Color(0xFF111319),
      appBar: AppBar(
        title: const Text(
          "Statistics",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer(
        builder: (context, ref, _) {
          final usageAsync = ref.watch(usageListProvider);
          final weeklyAsync = ref.watch(weeklyUsageProvider);
          return RefreshIndicator(
            color: const Color(0xFF818CF8),
            backgroundColor: const Color(0xFF1E212A),
            onRefresh: () async => {
              ref.invalidate(usageListProvider),
              ref.invalidate(weeklyUsageProvider),
            },
            child: usageAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("Error: $e")),
              data: (apps) {
                double totalMinToday = apps.fold(
                  0.0,
                  (sum, item) => sum + item.usage.inMinutes,
                );

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTypeTab(),
                      const SizedBox(height: 20),
                      _buildSummaryCard(
                        Duration(minutes: totalMinToday.toInt()),
                      ),
                      const SizedBox(height: 30),

                      weeklyAsync.when(
                        data: (weeklyData) => _buildChart(weeklyData, labels),
                        loading: () => const SizedBox(
                          height: 220,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (e, _) => Text("Gagal memuat grafik: $e"),
                      ),

                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Most used apps",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            DateFormat(' d MMMM yyyy').format(DateTime.now()),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const UsageList(),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypeTab() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E212A),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildSummaryCard(Duration total) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(
            Icons.phone_android_rounded,
            color: Color(0xFF2DD4BF),
            size: 32,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Screen time",
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                "${total.inHours}h ${total.inMinutes % 60}m",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<double> data, List<String> labels) {
    final maxVal = data.isEmpty ? 0.0 : data.reduce((a, b) => a > b ? a : b);
    final maxY = ((maxVal / 60).ceil() * 60).toDouble();

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxY > 0 ? maxY : 120,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => const Color(0xFF1E293B),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final double totalMinute = rod.toY;

                final int hours = totalMinute ~/ 60;
                final int minutes = (totalMinute % 60).toInt();

                return BarTooltipItem(
                  "",
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  children: [
                    TextSpan(
                      text: hours > 0 ? "${hours}j ${minutes}m" : "${minutes}m",
                      style: const TextStyle(
                        color: Color(0xFF818CF8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                getTitlesWidget: (v, m) {
                  if (v % 60 == 0)
                    return Text(
                      "${(v / 60).toInt()}h",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    );
                  return const SizedBox();
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, m) {
                  int idx = v.toInt();
                  if (idx < labels.length)
                    return SideTitleWidget(
                      meta: m,
                      child: Text(
                        labels[idx],
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    );
                  return const SizedBox();
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 60,
            getDrawingHorizontalLine: (v) => FlLine(
              color: Colors.white10,
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: data
              .asMap()
              .entries
              .map(
                (e) => BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value,
                      width: 16,
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF818CF8), Color(0xFFC7D2FE)],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
