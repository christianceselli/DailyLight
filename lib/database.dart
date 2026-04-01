import 'dart:math';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'data/bible_verse_pool.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        event_date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        due_time TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        content TEXT NOT NULL,
        task_id INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bible_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        scripture_reference TEXT,
        scripture_text TEXT,
        note_content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE weekly_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        week_key TEXT NOT NULL,
        day_name TEXT NOT NULL,
        day_order INTEGER NOT NULL,
        reading TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _seedCurrentWeekReadings(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS tasks');
      await db.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          event_id INTEGER NOT NULL,
          title TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          due_time TEXT,
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS notes');
      await db.execute('''
        CREATE TABLE notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          content TEXT NOT NULL,
          task_id INTEGER,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE SET NULL
        )
      ''');
    }

    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS bible_notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          scripture_reference TEXT,
          scripture_text TEXT,
          note_content TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS weekly_readings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          week_key TEXT NOT NULL,
          day_name TEXT NOT NULL,
          day_order INTEGER NOT NULL,
          reading TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 6) {
      await db.delete('weekly_readings');
      await _seedCurrentWeekReadings(db);
    }
  }

  String _weekKeyForDate(DateTime date) {
    final monday = DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - 1));
    final year = monday.year.toString().padLeft(4, '0');
    final month = monday.month.toString().padLeft(2, '0');
    final day = monday.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  List<Map<String, dynamic>> _generateRandomWeeklyReadings() {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final random = Random();
    final pool = generateAllBibleVerseReferences()..shuffle(random);
    final selected = pool.take(7).toList();

    return List.generate(7, (index) {
      return {
        'day_name': days[index],
        'day_order': index + 1,
        'reading': selected[index],
      };
    });
  }

  Future<void> _seedCurrentWeekReadings(Database db) async {
    final now = DateTime.now();
    final weekKey = _weekKeyForDate(now);

    final existing = await db.query(
      'weekly_readings',
      where: 'week_key = ?',
      whereArgs: [weekKey],
    );

    if (existing.isNotEmpty) return;

    final randomReadings = _generateRandomWeeklyReadings();
    final nowIso = DateTime.now().toIso8601String();

    final batch = db.batch();

    for (final item in randomReadings) {
      batch.insert('weekly_readings', {
        'week_key': weekKey,
        'day_name': item['day_name'],
        'day_order': item['day_order'],
        'reading': item['reading'],
        'created_at': nowIso,
      });
    }

    await batch.commit(noResult: true);
  }

  Future<int> insertEvent(Map<String, dynamic> event) async {
    final db = await database;
    return await db.insert('events', event);
  }

  Future<List<Map<String, dynamic>>> getEvents() async {
    final db = await database;
    return await db.query('events', orderBy: 'event_date ASC');
  }

  Future<List<Map<String, dynamic>>> getEventsByDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await db.query(
      'events',
      where: 'event_date >= ? AND event_date < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'event_date ASC',
    );
  }

  Future<int> deleteEvent(int id) async {
    final db = await database;
    return await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateEvent(Map<String, dynamic> event) async {
    final db = await database;
    return await db.update(
      'events',
      event,
      where: 'id = ?',
      whereArgs: [event['id']],
    );
  }

  Future<int> insertTask(Map<String, dynamic> task) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT MAX(sort_order) as max_order FROM tasks WHERE event_id = ?',
      [task['event_id']],
    );

    final maxOrder = (result.first['max_order'] as int?) ?? -1;
    final newTask = Map<String, dynamic>.from(task);
    newTask['sort_order'] = maxOrder + 1;

    return await db.insert('tasks', newTask);
  }

  Future<List<Map<String, dynamic>>> getTasksByEvent(int eventId) async {
    final db = await database;
    return await db.query(
      'tasks',
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'sort_order ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllTasksWithEventTitles() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        tasks.id,
        tasks.title,
        tasks.event_id,
        tasks.is_completed,
        tasks.due_time,
        tasks.sort_order,
        tasks.created_at,
        events.title AS event_title,
        events.event_date AS event_date
      FROM tasks
      INNER JOIN events ON tasks.event_id = events.id
      ORDER BY events.event_date ASC, tasks.sort_order ASC
    ''');
  }

  Future<int> updateTask(Map<String, dynamic> task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task,
      where: 'id = ?',
      whereArgs: [task['id']],
    );
  }

  Future<int> toggleTaskCompleted(int id, bool isCompleted) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> reorderTasks(int eventId, List<int> orderedIds) async {
    final db = await database;
    final batch = db.batch();

    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(
        'tasks',
        {'sort_order': i},
        where: 'id = ?',
        whereArgs: [orderedIds[i]],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getTaskCountsForEvent(int eventId) async {
    final db = await database;

    final total = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE event_id = ?',
      [eventId],
    );

    final done = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE event_id = ? AND is_completed = 1',
      [eventId],
    );

    return {
      'total': Sqflite.firstIntValue(total) ?? 0,
      'done': Sqflite.firstIntValue(done) ?? 0,
    };
  }

  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('notes', note);
  }

  Future<int> updateNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.update(
      'notes',
      note,
      where: 'id = ?',
      whereArgs: [note['id']],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        notes.id,
        notes.title,
        notes.content,
        notes.task_id,
        notes.created_at,
        notes.updated_at,
        tasks.title AS task_title,
        events.title AS event_title
      FROM notes
      LEFT JOIN tasks ON notes.task_id = tasks.id
      LEFT JOIN events ON tasks.event_id = events.id
      ORDER BY notes.updated_at DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getIndependentNotes() async {
    final db = await database;
    return await db.query(
      'notes',
      where: 'task_id IS NULL',
      orderBy: 'updated_at DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getNotesByTask(int taskId) async {
    final db = await database;
    return await db.query(
      'notes',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'updated_at DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getTaskLinkedNotes() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        notes.id,
        notes.title,
        notes.content,
        notes.task_id,
        notes.created_at,
        notes.updated_at,
        tasks.title AS task_title,
        events.title AS event_title
      FROM notes
      INNER JOIN tasks ON notes.task_id = tasks.id
      INNER JOIN events ON tasks.event_id = events.id
      ORDER BY notes.updated_at DESC
    ''');
  }

  Future<int> insertBibleNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('bible_notes', note);
  }

  Future<int> updateBibleNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.update(
      'bible_notes',
      note,
      where: 'id = ?',
      whereArgs: [note['id']],
    );
  }

  Future<int> deleteBibleNote(int id) async {
    final db = await database;
    return await db.delete('bible_notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllBibleNotes() async {
    final db = await database;
    return await db.query('bible_notes', orderBy: 'updated_at DESC');
  }

  Future<List<Map<String, dynamic>>> getWeeklyReadingsForDate(DateTime date) async {
    final db = await database;
    final weekKey = _weekKeyForDate(date);

    final existing = await db.query(
      'weekly_readings',
      where: 'week_key = ?',
      whereArgs: [weekKey],
      orderBy: 'day_order ASC',
    );

    if (existing.isNotEmpty) return existing;

    final nowIso = DateTime.now().toIso8601String();
    final randomReadings = _generateRandomWeeklyReadings();

    final batch = db.batch();
    for (final item in randomReadings) {
      batch.insert('weekly_readings', {
        'week_key': weekKey,
        'day_name': item['day_name'],
        'day_order': item['day_order'],
        'reading': item['reading'],
        'created_at': nowIso,
      });
    }
    await batch.commit(noResult: true);

    return await db.query(
      'weekly_readings',
      where: 'week_key = ?',
      whereArgs: [weekKey],
      orderBy: 'day_order ASC',
    );
  }

  Future<int> getEventsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM events');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTasksCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getNotesCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM notes');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, int>> getDashboardCounts() async {
    return {
      'events': await getEventsCount(),
      'tasks': await getTasksCount(),
      'notes': await getNotesCount(),
    };
  }

  Future<int> getEventsCountByDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM events
      WHERE event_date >= ? AND event_date < ?
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    return Sqflite.firstIntValue(result) ?? 0;
  }
}
