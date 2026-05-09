// home_page.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/services/permission_service.dart';

import '../providers/providers.dart';
import '../widgets/app_tile.dart';
import '../widgets/summary_card.dart';
import '../widgets/weekly_chart.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/usage_service.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final granted = await checkUsagePermission();

      if (!granted) return;

      await _sync();
    });

    _timer = Timer.periodic(const Duration(minutes: 5), (_) async {
      if (!mounted) return;

      await _sync();
    });
  }

  Future<void> _sync() async {
    if (!mounted) return;

    /// 🔥 AMBIL DATA DEVICE
    final apps = await ref.read(usageListProvider.future);

    if (!mounted) return;

    /// 🔥 SYNC KE FIREBASE
    await ref.read(firebaseServiceProvider).syncUsage(apps);

    if (!mounted) return;

    /// 🔥 REFRESH FIREBASE DATA
    ref.invalidate(todayAppsProvider);
    ref.invalidate(weeklyUsageProvider);
  }

  Future<void> _selectDate(BuildContext context) async {
    final selectedDate = ref.read(selectedDateProvider);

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
              surface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(todayAppsProvider);

    final weeklyAsync = ref.watch(weeklyUsageProvider);

    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,

        title: const Text(
          'Statistics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _sync,

        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              /// 🔥 SUMMARY
              appsAsync.when(
                data: (list) {
                  int total = 0;

                  for (final app in list) {
                    total += app.totalMinutes;
                  }

                  return SummaryCard(totalMinutes: total);
                },

                loading: () => const SummaryCard(totalMinutes: 0),

                error: (_, __) => const SummaryCard(totalMinutes: 0),
              ),

              const SizedBox(height: 30),

              InkWell(
                onTap: () => _selectDate(context),

                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),

                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Color(0xFF818CF8),
                      ),

                      const SizedBox(width: 10),

                      Text(
                        DateFormat('EEEE, d MMM yyyy').format(selectedDate),

                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              /// 🔥 WEEKLY CHART
              const Text(
                'Weekly Activity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              weeklyAsync.when(
                data: (data) {
                  return WeeklyChart(data: data);
                },

                loading: () => const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),

                error: (e, _) =>
                    Text('$e', style: const TextStyle(color: Colors.redAccent)),
              ),

              const SizedBox(height: 30),

              /// 🔥 APPS TITLE
              Text(
                selectedDate.day == DateTime.now().day
                    ? 'Apps Used Today'
                    : 'Apps Used on ${DateFormat('d MMM').format(selectedDate)}',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              /// 🔥 APPS LIST
              appsAsync.when(
                data: (list) {
                  if (list.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(30),

                      child: Center(
                        child: Text(
                          'No usage data',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,

                    itemBuilder: (context, index) {
                      final app = list[index];

                      return AppTile(app: app);
                    },
                  );
                },

                loading: () => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),

                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(20),

                  child: Text(
                    '$e',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
