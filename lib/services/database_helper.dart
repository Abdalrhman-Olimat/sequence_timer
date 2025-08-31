import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/timer_group.dart';
import '../models/timer_item.dart';

/// Database helper for managing timer groups and timers
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'timer_groups.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create timer_groups table
    await db.execute('''
      CREATE TABLE timer_groups(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Create timers table
    await db.execute('''
      CREATE TABLE timers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        duration_in_seconds INTEGER NOT NULL,
        group_id INTEGER NOT NULL,
        FOREIGN KEY (group_id) REFERENCES timer_groups (id) ON DELETE CASCADE
      )
    ''');
  }

  // Timer Groups CRUD operations
  Future<int> insertTimerGroup(TimerGroup group) async {
    final db = await database;
    return await db.insert('timer_groups', group.toMap());
  }

  Future<List<TimerGroup>> getAllTimerGroups() async {
    final db = await database;
    final maps = await db.query('timer_groups', orderBy: 'name ASC');
    
    List<TimerGroup> groups = [];
    for (var map in maps) {
      final group = TimerGroup.fromMap(map);
      final timers = await getTimersForGroup(group.id!);
      groups.add(group.copyWith(timers: timers));
    }
    
    return groups;
  }

  Future<TimerGroup?> getTimerGroup(int id) async {
    final db = await database;
    final maps = await db.query(
      'timer_groups',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final group = TimerGroup.fromMap(maps.first);
    final timers = await getTimersForGroup(id);
    return group.copyWith(timers: timers);
  }

  Future<int> updateTimerGroup(TimerGroup group) async {
    final db = await database;
    return await db.update(
      'timer_groups',
      group.toMap(),
      where: 'id = ?',
      whereArgs: [group.id],
    );
  }

  Future<int> deleteTimerGroup(int id) async {
    final db = await database;
    // Delete all timers in the group first
    await db.delete('timers', where: 'group_id = ?', whereArgs: [id]);
    // Then delete the group
    return await db.delete('timer_groups', where: 'id = ?', whereArgs: [id]);
  }

  // Timers CRUD operations
  Future<int> insertTimer(TimerItem timer) async {
    final db = await database;
    return await db.insert('timers', timer.toMap());
  }

  Future<List<TimerItem>> getTimersForGroup(int groupId) async {
    final db = await database;
    final maps = await db.query(
      'timers',
      where: 'group_id = ?',
      whereArgs: [groupId],
      orderBy: 'id ASC',
    );

    return maps.map((map) => TimerItem.fromMap(map)).toList();
  }

  Future<int> updateTimer(TimerItem timer) async {
    final db = await database;
    return await db.update(
      'timers',
      timer.toMap(),
      where: 'id = ?',
      whereArgs: [timer.id],
    );
  }

  Future<int> deleteTimer(int id) async {
    final db = await database;
    return await db.delete('timers', where: 'id = ?', whereArgs: [id]);
  }

  // Utility methods
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'timer_groups.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
