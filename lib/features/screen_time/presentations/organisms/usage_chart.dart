import 'package:flutter/material.dart';

class UsageChart extends StatelessWidget {
  final List<double> data;
  final List<String> labels;

  const UsageChart({super.key, required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Text("No data");
    }

    final max = data.reduce((a, b) => a > b ? a : b);

    return Column(
      children: List.generate(data.length, (i) {
        final value = data[i];
        final percent = value / max;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(labels[i], overflow: TextOverflow.ellipsis),
              ),
              Expanded(
                child: LinearProgressIndicator(value: percent, minHeight: 10),
              ),
              const SizedBox(width: 8),
              Text("${value.toInt()}m"),
            ],
          ),
        );
      }),
    );
  }
}
