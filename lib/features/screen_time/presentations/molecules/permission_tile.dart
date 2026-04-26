import 'package:flutter/material.dart';

class PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final bool granted;
  final VoidCallback onTap;

  const PermissionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.granted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(desc),
        trailing: granted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : ElevatedButton(onPressed: onTap, child: const Text("Allow")),
      ),
    );
  }
}
