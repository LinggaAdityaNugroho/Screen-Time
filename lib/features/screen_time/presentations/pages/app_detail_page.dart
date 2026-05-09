import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:device_apps/device_apps.dart';

import '../../data/models/app_usage_model.dart';
import '../../data/services/firebase_service.dart';
import '../../data/services/usage_service.dart';

class AppDetailPage extends StatefulWidget {
  final AppUsageModel app;

  const AppDetailPage({super.key, required this.app});

  @override
  State<AppDetailPage> createState() => _AppDetailPageState();
}

class _AppDetailPageState extends State<AppDetailPage> {
  final FirebaseService _firebaseService = FirebaseService();

  bool isLoading = true;

  List<double> weeklyData = [];

  int totalMinutes = 0;

  int highestMinutes = 0;

  String highestDay = '-';

  @override
  void initState() {
    super.initState();

    loadData();
  }

  List<String> last7Days = [];

  Future<void> loadData() async {
    final data = await _firebaseService.getAppWeeklyUsage(
      widget.app.packageName,
    );

    final now = DateTime.now();
    List<String> labels = [];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      labels.add(DateFormat('E').format(day)); // Hasil: Mon, Tue, dst.
    }

    int total = 0;
    int highest = 0;
    int highestIndex = 0;

    for (int i = 0; i < data.length; i++) {
      final value = data[i].toInt();

      total += value;

      if (value > highest) {
        highest = value;
        highestIndex = i;
      }
    }

    final days = List.generate(7, (index) {
      return now.subtract(Duration(days: 6 - index));
    });

    setState(() {
      weeklyData = data;

      totalMinutes = total;

      highestMinutes = highest;

      last7Days = labels;

      highestDay = DateFormat('EEEE').format(days[highestIndex]);

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        title: Text(
          widget.app.appName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  /// HEADER CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: Column(
                      children: [
                        /// ICON
                        /// ICON SECTION
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: FutureBuilder(
                            // 🔥 Ambil data ikon langsung dari sistem berdasarkan package name
                            future: DeviceApps.getApp(
                              widget.app.packageName,
                              true,
                            ),
                            builder: (context, snapshot) {
                              if (snapshot.hasData &&
                                  snapshot.data is ApplicationWithIcon) {
                                final appWithIcon =
                                    snapshot.data as ApplicationWithIcon;
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Image.memory(
                                    appWithIcon.icon,
                                    fit: BoxFit.cover,
                                  ),
                                );
                              }

                              // Default icon jika masih loading atau app tidak ditemukan
                              return const Icon(
                                Icons.apps,
                                color: Colors.white38,
                                size: 40,
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// APP NAME
                        Text(
                          widget.app.appName,
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        /// PACKAGE
                        Text(
                          widget.app.packageName,
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 20),

                        /// TODAY USAGE
                        Text(
                          UsageService.formatTime(widget.app.totalMinutes),

                          style: const TextStyle(
                            color: Color(0xFF818CF8),
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Today Usage',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// STATS
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'Weekly Total',
                          value: UsageService.formatTime(totalMinutes),
                          icon: Icons.timer,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: _buildStatCard(
                          title: 'Highest Day',
                          value: highestDay,
                          subtitle: UsageService.formatTime(highestMinutes),
                          icon: Icons.bar_chart,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  /// CHART TITLE
                  const Text(
                    'Weekly Activity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// CHART
                  Container(
                    height: 280,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,

                        maxY: weeklyData.isEmpty
                            ? 60
                            : weeklyData.reduce((a, b) => a > b ? a : b) + 30,

                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,

                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Colors.white10,
                              strokeWidth: 1,
                            );
                          },
                        ),

                        borderData: FlBorderData(show: false),

                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 42,

                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${(value ~/ 60)}h',
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 10,
                                  ),
                                );
                              },
                            ),
                          ),

                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,

                              getTitlesWidget: (value, meta) {
                                int index = value.toInt();

                                if (index < 0 || index >= last7Days.length) {
                                  return const SizedBox();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 10),

                                  child: Text(
                                    last7Days[index],
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        barGroups: weeklyData.asMap().entries.map((entry) {
                          return BarChartGroupData(
                            x: entry.key,

                            barRods: [
                              BarChartRodData(
                                toY: entry.value,
                                width: 18,

                                borderRadius: BorderRadius.circular(8),

                                color: const Color(0xFF818CF8),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// INSIGHT
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Usage Insight',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'You spent ${UsageService.formatTime(totalMinutes)} on ${widget.app.appName} this week.',
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Most active day: $highestDay (${UsageService.formatTime(highestMinutes)})',
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    String? subtitle,
  }) {
    return Container(
      // 🔥 Beri tinggi minimal agar kedua kartu selalu sama tingginya
      constraints: const BoxConstraints(minHeight: 130),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween, // 🔥 Biarkan konten menyebar
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF818CF8)),
              const SizedBox(height: 14),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          // 🔥 Bagian subtitle dibuat conditional namun tetap menjaga layout
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ] else ...[
            // Jika tidak ada subtitle, beri SizedBox kosong dengan tinggi yang sama
            // agar kartu pertama tidak mengerut
            const SizedBox(height: 17),
          ],
        ],
      ),
    );
  }
}
