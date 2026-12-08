import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../utils/local_store_helper.dart';

class LocalDbHelper {
  static final LocalDbHelper instance = LocalDbHelper._internal();
  static Database? _database;

  // Web localStorage keys
  static const String _webCattleKey = 'televet_madura_cattle_v2';
  static const String _webPredictionKey = 'televet_madura_predictions_v2';
  static const String _webWeightLogKey = 'televet_madura_weight_logs_v2';
  static const String _webHealthLogKey = 'televet_madura_health_logs_v2';

  // In-memory fallback untuk web / test
  final List<Map<String, dynamic>> _memCattle = [];
  final List<Map<String, dynamic>> _memPredictions = [];
  final List<Map<String, dynamic>> _memWeightLogs = [];
  final List<Map<String, dynamic>> _memHealthLogs = [];
  bool _webLoaded = false;
  bool _useMemoryFallback = false;

  LocalDbHelper._internal();

  @visibleForTesting
  void resetInMemoryForTest() {
    _memCattle.clear();
    _memPredictions.clear();
    _memWeightLogs.clear();
    _memHealthLogs.clear();
    _webLoaded = false;
  }

  Future<Database?> _tryDatabase() async {
    if (kIsWeb || _useMemoryFallback) {
      _ensureWebLoaded();
      return null;
    }
    try {
      return await database;
    } catch (_) {
      _useMemoryFallback = true;
      _ensureWebLoaded();
      return null;
    }
  }

  void _ensureWebLoaded() {
    if (_webLoaded) return;
    _webLoaded = true;
    _memCattle.addAll(_readWebList(_webCattleKey));
    _memPredictions.addAll(_readWebList(_webPredictionKey));
    _memWeightLogs.addAll(_readWebList(_webWeightLogKey));
    _memHealthLogs.addAll(_readWebList(_webHealthLogKey));
  }

  List<Map<String, dynamic>> _readWebList(String key) {
    try {
      final raw = WebLocalStore.read(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  void _saveWebList(String key, List<Map<String, dynamic>> list) {
    try {
      WebLocalStore.write(key, jsonEncode(list));
    } catch (_) {}
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sapi_madura_offline.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cattle (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tag_number TEXT NOT NULL UNIQUE,
        name TEXT,
        initial_weight REAL NOT NULL,
        entry_age_months INTEGER NOT NULL,
        gender TEXT NOT NULL,
        feed_type TEXT NOT NULL,
        daily_feed_amount REAL NOT NULL,
        feed_frequency INTEGER NOT NULL,
        health_condition TEXT NOT NULL,
        vaccination_status TEXT NOT NULL,
        target_weight REAL NOT NULL,
        category TEXT,
        chest_girth REAL,
        body_length REAL,
        photo_url TEXT,
        predicted_adg REAL,
        days_to_harvest INTEGER,
        notes TEXT,
        has_concentrate INTEGER,
        has_molasses INTEGER,
        estimated_harvest_date TEXT,
        model_used TEXT,
        confidence_score REAL,
        veterinary_recommendation TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cattle_id INTEGER,
        cattle_tag TEXT,
        recorded_date TEXT NOT NULL,
        chest_girth REAL,
        body_length REAL,
        recorded_weight REAL NOT NULL,
        adg REAL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE prediction_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cattle_id INTEGER,
        cattle_tag TEXT,
        initial_weight REAL NOT NULL,
        target_weight REAL NOT NULL,
        predicted_adg REAL NOT NULL,
        estimated_days INTEGER NOT NULL,
        estimated_harvest_date TEXT NOT NULL,
        feed_type TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE health_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cattle_tag TEXT NOT NULL,
        cattle_name TEXT NOT NULL,
        diagnosis TEXT NOT NULL,
        cf_score REAL NOT NULL,
        symptoms TEXT NOT NULL,
        medication TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeTables(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final alters = [
        'ALTER TABLE cattle ADD COLUMN category TEXT',
        'ALTER TABLE cattle ADD COLUMN chest_girth REAL',
        'ALTER TABLE cattle ADD COLUMN body_length REAL',
        'ALTER TABLE cattle ADD COLUMN photo_url TEXT',
        'ALTER TABLE cattle ADD COLUMN predicted_adg REAL',
        'ALTER TABLE cattle ADD COLUMN days_to_harvest INTEGER',
        'ALTER TABLE cattle ADD COLUMN notes TEXT',
        'ALTER TABLE weight_logs ADD COLUMN cattle_tag TEXT',
        'ALTER TABLE weight_logs ADD COLUMN chest_girth REAL',
        'ALTER TABLE weight_logs ADD COLUMN body_length REAL',
      ];
      for (final sql in alters) {
        try {
          await db.execute(sql);
        } catch (_) {}
      }
      await db.execute('''
        CREATE TABLE IF NOT EXISTS health_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          cattle_tag TEXT NOT NULL,
          cattle_name TEXT NOT NULL,
          diagnosis TEXT NOT NULL,
          cf_score REAL NOT NULL,
          symptoms TEXT NOT NULL,
          medication TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      final v3Alters = [
        'ALTER TABLE cattle ADD COLUMN has_concentrate INTEGER',
        'ALTER TABLE cattle ADD COLUMN has_molasses INTEGER',
        'ALTER TABLE cattle ADD COLUMN estimated_harvest_date TEXT',
        'ALTER TABLE cattle ADD COLUMN model_used TEXT',
        'ALTER TABLE cattle ADD COLUMN confidence_score REAL',
        'ALTER TABLE cattle ADD COLUMN veterinary_recommendation TEXT',
      ];
      for (final sql in v3Alters) {
        try {
          await db.execute(sql);
        } catch (_) {}
      }
    }
  }

  Future<int> insertCattle(Map<String, dynamic> row) async {
    final normIncoming = (row['tag_number'] ?? '')
        .toString()
        .replaceAll('#', '')
        .trim()
        .toUpperCase();

    final db = await _tryDatabase();
    if (db == null) {
      final copy = Map<String, dynamic>.from(row);
      final idx = _memCattle.indexWhere(
        (e) =>
            (e['tag_number'] ?? '')
                .toString()
                .replaceAll('#', '')
                .trim()
                .toUpperCase() ==
            normIncoming,
      );
      if (idx != -1) {
        copy['id'] = _memCattle[idx]['id'] ?? (idx + 1);
        _memCattle[idx] = copy;
      } else {
        final nextId = _memCattle.isEmpty ? 1 : ((_memCattle.first['id'] as int? ?? _memCattle.length) + 1);
        copy['id'] ??= nextId;
        _memCattle.insert(0, copy);
      }
      _saveWebList(_webCattleKey, _memCattle);
      return copy['id'] as int? ?? 1;
    }

    final existing = await db.query('cattle', columns: ['id', 'tag_number']);
    for (final item in existing) {
      final itemNorm = (item['tag_number'] ?? '')
          .toString()
          .replaceAll('#', '')
          .trim()
          .toUpperCase();
      if (itemNorm == normIncoming && item['tag_number'] != row['tag_number']) {
        await db.delete('cattle', where: 'id = ?', whereArgs: [item['id']]);
      }
    }
    return await db.insert('cattle', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllCattle() async {
    final db = await _tryDatabase();
    if (db == null) {
      return List<Map<String, dynamic>>.from(_memCattle);
    }

    return await db.query('cattle', orderBy: 'id DESC');
  }

  Future<int> insertPrediction(Map<String, dynamic> row) async {
    final db = await _tryDatabase();
    if (db == null) {
      final copy = Map<String, dynamic>.from(row);
      copy['id'] ??= _memPredictions.length + 1;
      _memPredictions.insert(0, copy);
      _saveWebList(_webPredictionKey, _memPredictions);
      return copy['id'] as int;
    }

    return await db.insert('prediction_history', row);
  }

  Future<List<Map<String, dynamic>>> getPredictionHistory() async {
    final db = await _tryDatabase();
    if (db == null) {
      return List<Map<String, dynamic>>.from(_memPredictions);
    }

    return await db.query('prediction_history', orderBy: 'id DESC');
  }

  Future<int> insertWeightLog(Map<String, dynamic> row) async {
    final db = await _tryDatabase();
    if (db == null) {
      final copy = Map<String, dynamic>.from(row);
      copy['id'] ??= _memWeightLogs.length + 1;
      _memWeightLogs.insert(0, copy);
      _saveWebList(_webWeightLogKey, _memWeightLogs);
      return copy['id'] as int;
    }

    return await db.insert('weight_logs', row);
  }

  Future<List<Map<String, dynamic>>> getWeightLogs() async {
    final db = await _tryDatabase();
    if (db == null) {
      return List<Map<String, dynamic>>.from(_memWeightLogs);
    }

    return await db.query('weight_logs', orderBy: 'id DESC');
  }

  Future<int> insertHealthRecord(Map<String, dynamic> row) async {
    final db = await _tryDatabase();
    if (db == null) {
      final copy = Map<String, dynamic>.from(row);
      copy['id'] ??= _memHealthLogs.length + 1;
      _memHealthLogs.insert(0, copy);
      _saveWebList(_webHealthLogKey, _memHealthLogs);
      return copy['id'] as int;
    }

    return await db.insert('health_records', row);
  }

  Future<List<Map<String, dynamic>>> getHealthRecords() async {
    final db = await _tryDatabase();
    if (db == null) {
      return List<Map<String, dynamic>>.from(_memHealthLogs);
    }

    return await db.query('health_records', orderBy: 'id DESC');
  }

  Future<void> close() async {
    final db = await _tryDatabase();
    if (db == null) return;
    await db.close();
  }
}
