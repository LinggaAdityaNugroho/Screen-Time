import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:intl/intl.dart';

import 'focus_page.dart';
import '../providers/providers.dart';
import '../providers/focus_time_provider.dart';
import '../providers/insight_provider.dart';
import '../../data/services/insight_service.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(todayAppsProvider);
    final focusSeconds = ref.watch(focusTimeProvider);
    final insightAsync = ref.watch(insightProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF818CF8),
          backgroundColor: const Color(0xFF1E212A),
          onRefresh: () async {
            ref.invalidate(todayAppsProvider);
            ref.invalidate(insightProvider);
            ref.invalidate(focusTimeProvider);
            await Future.delayed(const Duration(milliseconds: 800));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                _buildHeader(),
                const SizedBox(height: 30),

                usageAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 100),
                      child: CircularProgressIndicator(
                        color: Color(0xFF818CF8),
                      ),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      "Error: $e",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  data: (apps) {
                    final totalMin = apps.fold<int>(
                      0,
                      (sum, item) => sum + item.totalMinutes,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 🔥 STATS SECTION WITH COMPARISON
                        _buildMainStats(ref, totalMin, focusSeconds),

                        const SizedBox(height: 35),

                        /// 📊 INSIGHT SECTION (Lebih Menonjol)
                        _buildInsightSection(insightAsync),

                        const SizedBox(height: 35),

                        /// 📱 TOP APPS SECTION
                        const Row(
                          children: [
                            SizedBox(width: 8),
                            Text(
                              "Top Apps Today",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildTopApps(apps, totalMin),

                        const SizedBox(height: 120),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFocusButton(context),
    );
  }

  // ================= MAIN STATS WITH COMPARISON =================

  Widget _buildMainStats(WidgetRef ref, int totalToday, int focusSeconds) {
    final now = DateTime.now();

    final yesterday = now.subtract(const Duration(days: 1));

    final todayStr = DateFormat('yyyy-MM-dd').format(now);

    final yesterdayStr = DateFormat('yyyy-MM-dd').format(yesterday);

    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .collection('app_usage')
          .snapshots(),
      builder: (context, snapshot) {
        int totalYesterday = 0;

        if (snapshot.hasData) {
          for (final doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;

            if (data['date'] == yesterdayStr) {
              totalYesterday += ((data['totalMinutes'] ?? 0) as num).toInt();
            }
          }
        }

        /// =========================
        /// 🔥 COMPARISON LOGIC
        /// =========================

        final diff = totalToday - totalYesterday;

        bool isIncrease = diff > 0;

        bool isSame = diff == 0;

        String compareText;

        Color compareColor;

        IconData compareIcon;

        if (isSame) {
          compareText = "Same as yesterday";

          compareColor = Colors.orangeAccent;

          compareIcon = Icons.remove_rounded;
        } else if (isIncrease) {
          /// hari ini lebih tinggi dari kemarin
          compareText = "+${_formatTime(diff)} ";

          /// 🔥 lebih banyak screen time = buruk
          compareColor = Colors.redAccent;

          compareIcon = Icons.arrow_upward_rounded;
        } else {
          /// hari ini lebih rendah = bagus
          compareText = "-${_formatTime(diff.abs())} ";

          compareColor = Colors.greenAccent;

          compareIcon = Icons.arrow_downward_rounded;
        }

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                "Screen Time",
                _formatTime(totalToday),
                Icons.query_stats_rounded,

                /// 🔥 comparison
                compareText,
                compareColor,
                compareIcon,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: _buildStatCard(
                "Focus Mode",
                _formatFocus(focusSeconds),
                Icons.track_changes_rounded,
                focusSeconds > 0 ? "Focus Active" : "Ready",
                const Color(0xFF34D399),
                Icons.bolt_rounded,
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    final user = FirebaseAuth.instance.currentUser;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        String name = snapshot.hasData && snapshot.data!.exists
            ? snapshot.data!.get('name')
            : "User";
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello,",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 16,
                  ),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // ================= INSIGHT SECTION =================

  Widget _buildInsightSection(AsyncValue<InsightResult> async) {
    return async.when(
      loading: () => const LinearProgressIndicator(color: Color(0xFF818CF8)),
      error: (_, __) => const SizedBox(),
      data: (data) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF818CF8).withOpacity(0.1),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFF818CF8),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Smart Insight",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('dd MMM').format(DateTime.now()),
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                data.mainSummary,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _miniInsight(Icons.timer_rounded, "${data.topHour}:00 Peak"),
                  _miniInsight(
                    Icons.psychology_rounded,
                    data.habit.split('\n').first,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _miniInsight(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF818CF8), size: 14),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  // ================= STAT CARD UI =================

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    String subValue,
    Color color,
    IconData arrowIcon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E212A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white38, size: 20),

          const SizedBox(height: 15),

          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(arrowIcon, color: color, size: 14),

              const SizedBox(width: 4),

              Expanded(
                child: Text(
                  subValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= TOP APPS =================

  Widget _buildTopApps(dynamic appsList, int totalMin) {
    final List<dynamic> sorted = [...appsList]
      ..sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));
    final top3 = sorted.take(3).toList();

    return Column(
      children: top3.map((app) {
        final percent = totalMin > 0 ? app.totalMinutes / totalMin : 0.0;
        return FutureBuilder<AppInfo?>(
          future: InstalledApps.getAppInfo(app.packageName),
          builder: (context, snapshot) {
            String name = app.appName;
            Widget iconWidget = const Icon(Icons.apps, color: Colors.white24);
            if (snapshot.hasData && snapshot.data?.icon != null) {
              name = snapshot.data!.name ?? name;
              iconWidget = Image.memory(
                snapshot.data!.icon!,
                fit: BoxFit.cover,
              );
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E212A),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 45,
                    height: 45,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: iconWidget,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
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
                  const SizedBox(width: 15),
                  Text(
                    _formatTime(app.totalMinutes),
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildFocusButton(BuildContext context) {
    return FloatingActionButton.extended(
      elevation: 10,
      backgroundColor: const Color(0xFF818CF8),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FocusPage()),
      ),
      label: const Text(
        "FOCUS NOW",
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      icon: const Icon(Icons.bolt_rounded, color: Colors.black),
    );
  }

  String _formatTime(int minutes) {
    int h = minutes ~/ 60;
    int m = minutes % 60;
    return h > 0 ? "${h}h ${m}m" : "${m}m";
  }

  String _formatFocus(int seconds) {
    int m = seconds ~/ 60;
    return "${m}m";
  }
}
