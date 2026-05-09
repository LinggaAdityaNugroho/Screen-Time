import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_apps/device_apps.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/app_usage_model.dart';
import '../../data/services/usage_service.dart';
import './app_detail_page.dart';

class AdminPage extends StatefulWidget {
  final String uid;
  final String name;

  const AdminPage({super.key, required this.uid, required this.name});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  DateTime selectedDate = DateTime.now();

  List<double> weeklyData = [];
  List<String> weeklyLabels = [];

  bool isChartLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyChart();
  }

  Future<void> _loadWeeklyChart() async {
    try {
      if (mounted) {
        setState(() {
          isChartLoading = true;
        });
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .collection('app_usage')
          .get();

      List<double> result = [];
      List<String> labels = [];

      for (int i = 6; i >= 0; i--) {
        final day = DateTime.now().subtract(Duration(days: i));

        final dateKey = DateFormat('yyyy-MM-dd').format(day);

        labels.add(DateFormat('E').format(day));

        int total = 0;

        for (final doc in snapshot.docs) {
          if (doc.id.contains(dateKey)) {
            total += ((doc.data())['totalMinutes'] ?? 0) as int;
          }
        }

        result.add(total.toDouble());
      }

      if (mounted) {
        setState(() {
          weeklyData = result;
          weeklyLabels = labels;
          isChartLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());

      if (mounted) {
        setState(() {
          isChartLoading = false;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF818CF8),
              surface: Color(0xFF1E212A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('EEEE, d MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = DateFormat('yyyy-MM-dd').format(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        title: Text(
          widget.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.uid)
            .collection('app_usage')
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allDocs = snapshot.data?.docs ?? [];

          final docs = allDocs.where((doc) {
            return doc.id.contains(dateKey);
          }).toList();

          docs.sort((a, b) {
            final aMinutes = (a['totalMinutes'] ?? 0) as int;
            final bMinutes = (b['totalMinutes'] ?? 0) as int;

            return bMinutes.compareTo(aMinutes);
          });

          int totalMinutes = 0;

          for (final doc in docs) {
            totalMinutes += ((doc['totalMinutes']) ?? 0) as int;
          }

          return RefreshIndicator(
            onRefresh: _loadWeeklyChart,

            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  /// SUMMARY
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),

                      gradient: const LinearGradient(
                        colors: [Color(0xFF818CF8), Color(0xFF6366F1)],
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Total Screen Time',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          UsageService.formatTime(totalMinutes),

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          _formatDate(selectedDate),

                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// DATE PICKER
                  GestureDetector(
                    onTap: _pickDate,

                    child: Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(18),
                      ),

                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF818CF8),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              _formatDate(selectedDate),

                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const Icon(
                            Icons.arrow_drop_down,
                            color: Colors.white54,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// WEEKLY TITLE
                  const Text(
                    'Weekly Activity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// CHART
                  Container(
                    height: 260,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(28),
                    ),

                    child: isChartLoading
                        ? const Center(child: CircularProgressIndicator())
                        : BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,

                              maxY: weeklyData.isEmpty
                                  ? 60
                                  : weeklyData.reduce((a, b) => a > b ? a : b) +
                                        30,

                              borderData: FlBorderData(show: false),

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

                                      if (index < 0 ||
                                          index >= weeklyLabels.length) {
                                        return const SizedBox();
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),

                                        child: Text(
                                          weeklyLabels[index],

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

                              barGroups: weeklyData.asMap().entries.map((e) {
                                return BarChartGroupData(
                                  x: e.key,

                                  barRods: [
                                    BarChartRodData(
                                      toY: e.value,
                                      width: 18,

                                      borderRadius: BorderRadius.circular(8),

                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF818CF8),
                                          Color(0xFF6366F1),
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),

                  const SizedBox(height: 30),

                  /// TITLE
                  const Text(
                    'Apps Usage Detail',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// EMPTY
                  if (docs.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(30),

                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(24),
                      ),

                      child: const Column(
                        children: [
                          Icon(
                            Icons.hourglass_empty_rounded,
                            size: 50,
                            color: Colors.white24,
                          ),

                          SizedBox(height: 12),

                          Text(
                            'No usage data on this date',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    ),

                  /// LIST
                  if (docs.isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),

                      itemCount: docs.length,

                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;

                        final minutes = data['totalMinutes'] ?? 0;

                        final percent = totalMinutes == 0
                            ? 0.0
                            : minutes / totalMinutes;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) => AppDetailPage(
                                  app: AppUsageModel(
                                    appName: data['appName'] ?? '-',
                                    packageName: data['packageName'] ?? '',
                                    totalMinutes: minutes,
                                    openCount: data['openCount'] ?? 0,
                                    date: data['date'] ?? '',
                                  ),
                                ),
                              ),
                            );
                          },

                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),

                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(24),
                            ),

                            child: Row(
                              children: [
                                /// ICON
                                SizedBox(
                                  width: 50,
                                  height: 50,

                                  child: FutureBuilder(
                                    future: DeviceApps.getApp(
                                      data['packageName'],
                                      true,
                                    ),

                                    builder: (context, snapshot) {
                                      if (snapshot.hasData &&
                                          snapshot.data
                                              is ApplicationWithIcon) {
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),

                                          child: Image.memory(
                                            (snapshot.data
                                                    as ApplicationWithIcon)
                                                .icon,
                                            fit: BoxFit.cover,
                                          ),
                                        );
                                      }

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF818CF8,
                                          ).withOpacity(0.15),

                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: const Icon(
                                          Icons.apps,
                                          color: Color(0xFF818CF8),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                const SizedBox(width: 14),

                                /// INFO
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        data['appName'] ?? '-',

                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,

                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 10),

                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),

                                        child: LinearProgressIndicator(
                                          value: percent,
                                          minHeight: 6,

                                          backgroundColor: Colors.white10,

                                          color: const Color(0xFF818CF8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 14),

                                /// TIME
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,

                                  children: [
                                    Text(
                                      UsageService.formatTime(minutes),

                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12,
                                      color: Colors.white24,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
