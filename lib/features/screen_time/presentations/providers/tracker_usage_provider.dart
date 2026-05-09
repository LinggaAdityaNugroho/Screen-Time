import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database/database_service.dart';

final todayUsageProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final db = await DatabaseService.db;

  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);

  return db.query(
    'usage_sessions',
    where: 'start_time >= ?',
    whereArgs: [startOfDay.millisecondsSinceEpoch],
  );
});

final weeklyUsageProvider = FutureProvider<List<double>>((ref) async {
  final db = await DatabaseService.db;

  List<double> weekly = List.filled(7, 0);

  final now = DateTime.now();
  final monday = now.subtract(Duration(days: now.weekday - 1));

  for (int i = 0; i < 7; i++) {
    final start = DateTime(monday.year, monday.month, monday.day + i);
    final end = start.add(const Duration(days: 1));

    final rows = await db.query(
      'usage_sessions',
      where: 'start_time >= ? AND start_time < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    double total = 0;

    for (var r in rows) {
      final s = DateTime.fromMillisecondsSinceEpoch(r['start_time'] as int);
      final e = DateTime.fromMillisecondsSinceEpoch(r['end_time'] as int);

      total += e.difference(s).inMinutes;
    }

    weekly[i] = total;
  }

  return weekly;
});
