import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../presentations/providers/pedometer_provider.dart';

class ActivityPage extends ConsumerWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsAsync = ref.watch(todayStepsProvider);
    final statusAsync = ref.watch(pedestrianStatusProvider);

    final formatter = NumberFormat('#,###');

    return Scaffold(
      backgroundColor: const Color(0xFF111319),
      appBar: AppBar(
        title: const Text(
          "Physical Activity",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            /// 🔥 STEP CARD
            stepsAsync.when(
              data: (steps) => _buildBigStepCard(formatter.format(steps)),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  _buildErrorCard("Sensor tidak tersedia / tidak didukung"),
            ),

            const SizedBox(height: 25),

            /// 🔥 STATUS + GOAL
            Row(
              children: [
                Expanded(
                  child: statusAsync.when(
                    data: (statusData) {
                      final isWalking = statusData.status == 'walking';

                      return _buildInfoCard(
                        "Status",
                        isWalking ? "WALKING" : "STOPPED",
                        isWalking
                            ? Icons.directions_walk
                            : Icons.accessibility_new,
                        isWalking ? Colors.greenAccent : Colors.orangeAccent,
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (_, __) => _buildInfoCard(
                      "Status",
                      "N/A",
                      Icons.help_outline,
                      Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildInfoCardStatic(
                    "Goal",
                    "5,000",
                    Icons.flag_rounded,
                    const Color(0xFF818CF8),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            /// 🔥 TIP
            const Text(
              "Health Tip",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            _buildTipCard(
              "Berjalan kaki 30 menit setiap hari membantu mengurangi stres dan meningkatkan fokus.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBigStepCard(String steps) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF818CF8), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          const Text(
            "STEPS TODAY",
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            steps,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 64,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text("Steps", style: TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E212A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCardStatic(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return _buildInfoCard(title, value, icon, color);
  }

  Widget _buildTipCard(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF818CF8).withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFF818CF8)),
          const SizedBox(width: 15),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(msg, style: const TextStyle(color: Colors.redAccent)),
      ),
    );
  }
}
