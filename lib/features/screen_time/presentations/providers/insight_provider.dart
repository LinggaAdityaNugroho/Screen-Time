import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database/database_service.dart';
import '../../data/services/insight_service.dart';

final insightProvider = FutureProvider<InsightResult>((ref) async {
  final db = await DatabaseService.db;

  final rows = await db.query('usage_sessions');

  final service = InsightService();
  return service.analyze(rows);
});
