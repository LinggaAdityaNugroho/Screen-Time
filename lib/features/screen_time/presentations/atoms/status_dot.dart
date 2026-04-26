import 'package:flutter/material.dart';

class StatusDot extends StatelessWidget {
  final bool isOverlimit;

  const StatusDot({super.key, required this.isOverlimit});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: isOverlimit ? Colors.red : Colors.green,
        shape: BoxShape.circle,
      ),
    );
  }
}
