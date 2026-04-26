String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;

  if (h > 0) {
    return '${h}h ${m}m';
  } else {
    return '${m}m';
  }
}
