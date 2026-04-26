import 'package:flutter/material.dart';

class OnboardingPageView extends StatelessWidget {
  final PageController controller;
  final Function(int) onChanged;

  const OnboardingPageView({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: controller,
      onPageChanged: onChanged,
      children: const [
        _Item(Icons.access_time, "Track Usage", "Monitor your apps"),
        _Item(Icons.bar_chart, "Analyze", "Understand habits"),
        _Item(Icons.notifications, "Limit", "Get alerts"),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _Item(this.icon, this.title, this.desc);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 100),
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 10),
        Text(desc),
      ],
    );
  }
}
