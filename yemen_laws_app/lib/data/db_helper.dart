import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// إصدار قاعدة البيانات المضمّنة. تتم ترقية النسخة المحلية مع نقل بيانات
/// المستخدم (المفضلة والملاحظات وسجل القراءة والبحث والملاحظات المرسلة).
const int dbAssetVersion = 4;

class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  static const _dbName = 'app_database.db';
  static const _assetPath = 'assets/db/app_database.db';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(documentsDir.path, _dbName);
    final versionMarker = File(p.join(documentsDir.path, '$_dbName.version'));
    final dbFile = File(dbPath);
    final needsCopy =
        !(await dbFile.exists()) || !(await _isUpToDate(versionMarker));

    if (needsCopy) {
      final snapshot = await _snapshotUserData(dbPath);
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final tempFile = File('$dbPath.new');
      await tempFile.writeAsBytes(bytes, flush: true);
      if (await dbFile.exists()) await dbFile.delete();
      await tempFile.rename(dbPath);

      final upgradedDb = await openDatabase(dbPath, readOnly: false);
      try {
        await _restoreUserData(upgradedDb, snapshot);
        await versionMarker.writeAsString(dbAssetVersion.toString());
      } catch (_) {
        await upgradedDb.close();
        rethrow;
      }
      return upgradedDb;
    }

    return openDatabase(dbPath, readOnly: false);
  }

  Future<bool> _isUpToDate(File versionMarker) async {
    if (!(await versionMarker.exists())) return false;
    final content = await versionMarker.readAsString();
    final storedVersion = int.tryParse(content.trim()) ?? -1;
    return storedVersion == dbAssetVersion;
  }

  Future<bool> _tableExists(DatabaseExecutor db, String table) async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
      [table],
    );
    return rows.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> _rows(
    DatabaseExecutor db,
    String table,
  ) async {
    if (!await _tableExists(db, table)) return [];
    final rows = await db.query(table);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<Map<String, dynamic>> _snapshotUserData(String dbPath) async {
    final file = File(dbPath);
    if (!(await file.exists())) return {};
    final oldDb = await openDatabase(dbPath, readOnly: true);
    try {
      Future<List<Map<String, dynamic>>> safeQuery(String sql) async {
        try {
          final rows = await oldDb.rawQuery(sql);
          return rows.map((row) => Map<String, dynamic>.from(row)).toList();
        } catch (_) {
          return [];
        }
      }

      return {
        'favorites': await safeQuery('''
          SELECT l.short_name AS law_key, m.number, f.created_at
          FROM favorites f
          JOIN mawad m ON m.id=f.mada_id
          JOIN laws l ON l.id=m.law_id
        '''),
        'article_notes': await safeQuery('''
          SELECT l.short_name AS law_key, m.number, n.note_text, n.updated_at
          FROM article_notes n
          JOIN mawad m ON m.id=n.mada_id
          JOIN laws l ON l.id=m.law_id
        '''),
        'reading_history': await safeQuery('''
          SELECT l.short_name AS law_key, m.number, h.opened_at
          FROM reading_history h
          JOIN mawad m ON m.id=h.mada_id
          JOIN laws l ON l.id=m.law_id
          ORDER BY h.id
        '''),
        'search_history': await _rows(oldDb, 'search_history'),
        'feedback_notes': await _rows(oldDb, 'feedback_notes'),
      };
    } finally {
      await oldDb.close();
    }
  }

  Future<int?> _findArticleId(
    Transaction txn,
    String? lawKey,
    String? number,
  ) async {
    if (lawKey == null || number == null) return null;
    final rows = await txn.rawQuery('''
      SELECT m.id
      FROM mawad m JOIN laws l ON l.id=m.law_id
      WHERE l.short_name=? AND m.number=?
      LIMIT 1
    ''', [lawKey, number]);
    if (rows.isEmpty) return null;
    return rows.first['id'] as int;
  }

  Future<void> _restoreUserData(
    Database db,
    Map<String, dynamic> snapshot,
  ) async {
    if (snapshot.isEmpty) return;
    await db.transaction((txn) async {
      final favorites =
          (snapshot['favorites'] as List<Map<String, dynamic>>?) ?? [];
      for (final row in favorites) {
        final id = await _findArticleId(
          txn,
          row['law_key'] as String?,
          row['number']?.toString(),
        );
        if (id != null) {
          await txn.insert(
            'favorites',
            {
              'mada_id': id,
              if (row['created_at'] != null) 'created_at': row['created_at'],
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }

      final notes =
          (snapshot['article_notes'] as List<Map<String, dynamic>>?) ?? [];
      for (final row in notes) {
        final id = await _findArticleId(
          txn,
          row['law_key'] as String?,
          row['number']?.toString(),
        );
        if (id != null) {
          await txn.insert(
            'article_notes',
            {
              'mada_id': id,
              'note_text': row['note_text'],
              if (row['updated_at'] != null) 'updated_at': row['updated_at'],
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      final history =
          (snapshot['reading_history'] as List<Map<String, dynamic>>?) ?? [];
      for (final row in history) {
        final id = await _findArticleId(
          txn,
          row['law_key'] as String?,
          row['number']?.toString(),
        );
        if (id != null) {
          await txn.insert(
            'reading_history',
            {
              'mada_id': id,
              if (row['opened_at'] != null) 'opened_at': row['opened_at'],
            },
          );
        }
      }

      final searches =
          (snapshot['search_history'] as List<Map<String, dynamic>>?) ?? [];
      for (final row in searches) {
        await txn.insert(
          'search_history',
          {
            'query': row['query'],
            if (row['searched_at'] != null) 'searched_at': row['searched_at'],
          },
        );
      }

      final feedback =
          (snapshot['feedback_notes'] as List<Map<String, dynamic>>?) ?? [];
      for (final row in feedback) {
        await txn.insert(
          'feedback_notes',
          {
            'body': row['body'],
            if (row['created_at'] != null) 'created_at': row['created_at'],
            if (row['sent'] != null) 'sent': row['sent'],
          },
        );
      }
    });
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
