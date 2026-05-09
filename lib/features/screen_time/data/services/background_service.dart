import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;

    final path = join(await getDatabasesPath(), 'usage.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usage_sessions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            package_name TEXT,
            start_time INTEGER,
            end_time INTEGER
          )
        ''');
      },
    );

    return _db!;
  }
}
