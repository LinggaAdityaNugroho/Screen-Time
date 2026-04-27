import 'package:flutter/material.dart';
import '../atoms/status_dot.dart';

class AppUsageItem extends StatelessWidget {
  final String appName;
  final String duration;
  final bool isOverlimit;

  const AppUsageItem({
    super.key,
    required this.appName,
    required this.duration,
    required this.isOverlimit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: StatusDot(isOverlimit: isOverlimit),
        title: Text(appName),
        trailing: Text(
          duration,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
