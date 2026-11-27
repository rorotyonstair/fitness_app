import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/workout_log.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'fitness.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            exercise_name TEXT NOT NULL,
            duration_sec INTEGER NOT NULL,
            kcal REAL NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> insertLog(WorkoutLog log) async {
    final db = await database;
    await db.insert('logs', log.toMap()..remove('id'));
  }

  Future<List<WorkoutLog>> getLogs() async {
    final db = await database;
    final rows = await db.query('logs', orderBy: 'date DESC');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  Future<void> deleteLog(int id) async {
    final db = await database;
    await db.delete('logs', where: 'id = ?', whereArgs: [id]);
  }
}