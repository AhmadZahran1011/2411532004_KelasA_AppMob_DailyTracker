import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task_model.dart';
import '../models/habit_model.dart';

class DatabaseService {
  DatabaseService._privateConstructor();

  static final DatabaseService instance =
      DatabaseService._privateConstructor();

  static Database? _database;

  static const String _databaseName = 'daily_tracker.db';
  static const int _databaseVersion = 2;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTasksTable(db);
        await _createHabitsTable(db);
        await _createHabitLogsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createHabitsTable(db);
          await _createHabitLogsTable(db);
        }
      },
    );
  }

  Future<void> _createTasksTable(Database db) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createHabitsTable(Database db) async {
    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  Future<void> _createHabitLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE habit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        completion_date TEXT NOT NULL,
        FOREIGN KEY (habit_id)
          REFERENCES habits (id)
          ON DELETE CASCADE,
        UNIQUE (habit_id, completion_date)
      )
    ''');
  }

  // =========================
  // TASK CRUD
  // =========================

  Future<int> insertTask(Task task) async {
    final db = await database;
    final map = task.toMap();
    map.remove('id');

    return await db.insert('tasks', map);
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;

    final result = await db.query(
      'tasks',
      orderBy: 'date ASC, time ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    final map = task.toMap();
    map.remove('id');

    return await db.update(
      'tasks',
      map,
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;

    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // HABIT CRUD
  // =========================

  Future<int> insertHabit(Habit habit) async {
    final db = await database;
    final map = habit.toMap();
    map.remove('id');

    return await db.insert('habits', map);
  }

  Future<List<Habit>> getAllHabits() async {
    final db = await database;

    final result = await db.query(
      'habits',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'id DESC',
    );

    return result.map((map) => Habit.fromMap(map)).toList();
  }

  Future<int> updateHabit(Habit habit) async {
    final db = await database;
    final map = habit.toMap();
    map.remove('id');

    return await db.update(
      'habits',
      map,
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<int> deleteHabit(int id) async {
    final db = await database;

    return await db.delete(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // HABIT COMPLETION LOGS
  // =========================

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<bool> isHabitCompleted(
    int habitId,
    DateTime date,
  ) async {
    final db = await database;

    final result = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND completion_date = ?',
      whereArgs: [habitId, _dateKey(date)],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<void> toggleHabitCompletion(
    int habitId,
    DateTime date,
  ) async {
    final db = await database;
    final dateKey = _dateKey(date);

    final existing = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND completion_date = ?',
      whereArgs: [habitId, dateKey],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      await db.delete(
        'habit_logs',
        where: 'habit_id = ? AND completion_date = ?',
        whereArgs: [habitId, dateKey],
      );
    } else {
      await db.insert(
        'habit_logs',
        {
          'habit_id': habitId,
          'completion_date': dateKey,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<Set<String>> getHabitCompletionDates(
    int habitId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;

    final result = await db.query(
      'habit_logs',
      columns: ['completion_date'],
      where: '''
        habit_id = ?
        AND completion_date >= ?
        AND completion_date <= ?
      ''',
      whereArgs: [
        habitId,
        _dateKey(startDate),
        _dateKey(endDate),
      ],
    );

    return result
        .map((row) => row['completion_date'] as String)
        .toSet();
  }

  Future<void> closeDatabase() async {
    final db = _database;

    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}