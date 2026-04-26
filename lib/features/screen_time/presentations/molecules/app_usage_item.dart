import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';
import '../atoms/status_dot.dart';

class AppUsageItem extends StatefulWidget {
  final String appName;
  final String packageName;
  final String duration;
  final bool isOverlimit;

  const AppUsageItem({
    super.key,
    required this.appName,
    required this.packageName,
    required this.duration,
    required this.isOverlimit,
  });

  @override
  State<AppUsageItem> createState() => _AppUsageItemState();
}

class _AppUsageItemState extends State<AppUsageItem> {
  Application? app;

  @override
  void initState() {
    super.initState();
    loadApp();
  }

  Future<void> loadApp() async {
    final result = await DeviceApps.getApp(widget.packageName, true);
    setState(() {
      app = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: app is ApplicationWithIcon
            ? Image.memory(
                (app as ApplicationWithIcon).icon,
                width: 32,
                height: 32,
              )
            : const Icon(Icons.apps),

        title: Text(widget.appName),

        subtitle: Row(
          children: [
            StatusDot(isOverlimit: widget.isOverlimit),
            const SizedBox(width: 8),
            Text(widget.duration),
          ],
        ),
      ),
    );
  }
}
