import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDB {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('fintrack_transaction.db');
    return _db!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_transaction TEXT UNIQUE,
            user_id INTEGER,
            amount REAL,
            category TEXT,
            needs REAL,
            wants REAL,
            savings REAL,
            note TEXT,
            date TEXT,
            is_income INTEGER,
            is_deleted INTEGER DEFAULT 0,
            is_synced INTEGER DEFAULT 0,
            created_at TIMESTAMP
          )
        ''');

        await db.execute('''
          CREATE TABLE savings_targets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_target_savings TEXT UNIQUE NOT NULL,
            title TEXT NOT NULL,
            target_amount REAL NOT NULL,
            current_amount REAL DEFAULT 0,
            deadline TEXT,
            created_at TEXT,
            is_deleted INTEGER DEFAULT 0,
            user_id TEXT,
            is_completed INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  /// 🔹 Ubah bool → int
  static Map<String, dynamic> _normalize(Map<String, dynamic> data) {
    final normalized = Map<String, dynamic>.from(data);
    for (var key in data.keys) {
      if (data[key] is bool) {
        normalized[key] = data[key] == true ? 1 : 0;
      }
    }
    return normalized;
  }

  // =============================
  // TRANSACTIONS
  // =============================

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await database;
    final normalized = _normalize(data);
    return await db.insert(
      'transactions',
      normalized,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getAll({
    bool includeDeleted = false,
  }) async {
    final db = await _db!;

    final result = await db.query(
      'transactions',
      where: includeDeleted ? null : 'is_deleted = 0',
    );

    return result;
  }

  // =============================
  // SAVINGS TARGETS
  // =============================

  static Future<int> insertSavingsFeature(Map<String, dynamic> data) async {
    final db = await database;
    final normalized = _normalize(data);

    return await db.insert(
      'savings_targets',
      normalized,
      conflictAlgorithm: ConflictAlgorithm.replace, // FIX: replace, not ignore
    );
  }

  static Future<void> updateSavingsFeature(Map<String, dynamic> data) async {
    final db = await database;
    final normalized = _normalize(data);

    await db.update(
      'savings_targets',
      normalized,
      where: 'id_target_savings = ?',
      whereArgs: [data['id_target_savings']],
    );
  }

  static Future<void> updateDeleteFlag(String idTarget) async {
    final db = await database;
    await db.update(
      'savings_targets',
      {'is_deleted': 1},
      where: 'id_target_savings = ?', // FIX
      whereArgs: [idTarget],
    );
  }

  static Future<void> deleteById(String idTarget) async {
    final db = await database;
    await db.delete(
      'savings_targets',
      where: 'id_target_savings = ?', // FIX
      whereArgs: [idTarget],
    );
  }

  static Future<List<Map<String, dynamic>>> getAllSavingtarget() async {
    final db = await database;
    final result = await db.query(
      'savings_targets',
      where: 'is_deleted = 0',
      orderBy: 'created_at DESC',
    );
    return result.map(_convertBoolean).toList();
  }

  static Future<List<Map<String, dynamic>>> getAllSavingtargetFiltered() async {
    final db = await database;
    return db.query('savings_targets', where: 'is_deleted = 0');
  }

  static Future<void> clearSavingsTable() async {
    final db = await database;
    await db.delete('savings_targets');
  }

  static Future<void> debugPrintAllsavings() async {
    final db = await database;
    final result = await db.query(
      'savings_targets',
      orderBy: 'created_at DESC',
    );

    debugPrint('============================');
    debugPrint('📦 LOCAL SAVINGS DATABASE');
    debugPrint('============================');
    for (var row in result) {
      debugPrint(row.toString());
    }
    debugPrint('Total rows: ${result.length}');
    debugPrint('============================');
  }

  /// 🔹 Ubah int → bool
  static Map<String, dynamic> _convertBoolean(Map<String, dynamic> row) {
    final converted = Map<String, dynamic>.from(row);
    row.forEach((key, value) {
      if (key.startsWith("is_") && value is int) {
        converted[key] = value == 1;
      }
    });
    return converted;
  }

  static Future<bool> checkIfSavingsExists(String id) async {
    final db = await database;

    final result = await db.query(
      'savings_targets',
      where: 'id_target_savings = ?',
      whereArgs: [id],
    );

    return result.isNotEmpty;
  }

  static Future<void> removeLocalDeletedSavings() async {
    final db = await database;

    await db.delete('savings_targets', where: 'is_deleted = 1');
  }

  static Future<void> markSavingsSynced(String idTarget) async {
    final db = await database;

    await db.update(
      'savings_targets',
      {'is_synced': 1},
      where: 'id_target_savings = ?',
      whereArgs: [idTarget],
    );
  }

  static Future<void> markSynced(String idTarget) async {
    final db = await database;
    await db.update(
      'transactions',
      {'is_synced': 1},
      where: 'user_id = ?',
      whereArgs: [idTarget],
    );
  }
}
