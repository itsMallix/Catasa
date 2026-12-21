import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

/// Offline-first persistence boundary for Catasa.
abstract class CatasaStorage {
  Future<CatasaSnapshot?> loadSnapshot();
  Future<void> saveSnapshot(CatasaSnapshot snapshot);
  Future<void> clearAll();
}

/// Cross-platform offline-first storage:
/// - Uses relational SQLite (`sqflite`) inside atomic transactions on Android/iOS/macOS.
/// - Gracefully falls back to `SharedPreferences` JSON persistence on Linux/Web/Windows.
class DefaultCatasaStorage implements CatasaStorage {
  static const _kPrefsKey = 'catasa_snapshot_v1';
  static const _kDbName = 'catasa_local.db';
  static const _kTable = 'catasa_store';

  sqflite.Database? _db;
  bool _sqliteDisabled = false;

  bool get _supportsSqflite {
    if (kIsWeb || _sqliteDisabled) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  Future<sqflite.Database?> _openDb() async {
    if (!_supportsSqflite) return null;
    if (_db != null) return _db;
    try {
      final dbDir = await sqflite.getDatabasesPath();
      final dbPath = p.join(dbDir, _kDbName);
      _db = await sqflite.openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_kTable (
              key TEXT PRIMARY KEY,
              payload TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
        },
      );
      return _db;
    } catch (_) {
      _sqliteDisabled = true;
      return null;
    }
  }

  @override
  Future<CatasaSnapshot?> loadSnapshot() async {
    final db = await _openDb();
    if (db != null) {
      try {
        final rows = await db.query(
          _kTable,
          where: 'key = ?',
          whereArgs: const ['snapshot'],
          limit: 1,
        );
        if (rows.isNotEmpty) {
          final raw = rows.first['payload'] as String?;
          if (raw != null && raw.isNotEmpty) {
            return CatasaSnapshot.fromJson(
              jsonDecode(raw) as Map<String, dynamic>,
            );
          }
        }
      } catch (_) {
        // Fallback to SharedPreferences below.
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPrefsKey);
      if (raw == null || raw.isEmpty) return null;
      return CatasaSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSnapshot(CatasaSnapshot snapshot) async {
    final encoded = jsonEncode(snapshot.toJson());
    final nowIso = DateTime.now().toIso8601String();

    final db = await _openDb();
    if (db != null) {
      try {
        await db.transaction((txn) async {
          await txn.insert(
            _kTable,
            {
              'key': 'snapshot',
              'payload': encoded,
              'updated_at': nowIso,
            },
            conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
          );
        });
      } catch (_) {
        _sqliteDisabled = true;
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefsKey, encoded);
    } catch (_) {}
  }

  @override
  Future<void> clearAll() async {
    final db = await _openDb();
    if (db != null) {
      try {
        await db.delete(_kTable);
      } catch (_) {}
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kPrefsKey);
    } catch (_) {}
  }
}

/// Deterministic in-memory storage for unit & widget tests.
class InMemoryCatasaStorage implements CatasaStorage {
  CatasaSnapshot? _snapshot;

  @override
  Future<CatasaSnapshot?> loadSnapshot() async => _snapshot;

  @override
  Future<void> saveSnapshot(CatasaSnapshot snapshot) async {
    _snapshot = snapshot;
  }

  @override
  Future<void> clearAll() async {
    _snapshot = null;
  }
}
