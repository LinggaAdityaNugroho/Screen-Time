import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String totalTime;

  const SummaryCard({super.key, required this.totalTime});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF4F8CFF), Color(0xFF6FC3FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Today", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            totalTime,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
