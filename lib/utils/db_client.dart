import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../common/global.dart';

/// 对应 package:ttasmr/utils/db_client.dart。
/// 源 APK 用 sqflite 建 ttasmr.db，表：search_record / download_record_v2 /
/// collect / history。
class DbClient {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, Global.dbName),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE search_record('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, keyword TEXT, time_created INTEGER)',
        );
        await db.execute(
          'CREATE TABLE download_record_v2('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, task_id TEXT, audio_id INTEGER, '
          'title TEXT, file_name TEXT, saved_dir TEXT, status TEXT, '
          'progress INTEGER, time_created INTEGER)',
        );
        await db.execute(
          'CREATE TABLE history('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, audio_id INTEGER, title TEXT, '
          'cover TEXT, position INTEGER, time_created INTEGER)',
        );
      },
    );
    return _db!;
  }

  static Future<int> createSearchRecord(String keyword) async {
    final db = await instance;
    return db.insert('search_record', {
      'keyword': keyword,
      'time_created': DateTime.now().millisecondsSinceEpoch,
    });
  }

  static Future<List<Map<String, dynamic>>> querySearchRecord() async {
    final db = await instance;
    return db.query('search_record', orderBy: 'time_created DESC', limit: 20);
  }

  static Future<void> insertSearchRecord(String keyword) async {
    await createSearchRecord(keyword);
  }

  static Future<void> clearSearchRecord() async {
    final db = await instance;
    await db.delete('search_record');
  }

  static Future<void> createDownloadRecordTable() async {
    await instance;
  }

  static Future<void> deleteDownloadRecord(String taskId) async {
    final db = await instance;
    await db.delete('download_record_v2', where: 'task_id = ?', whereArgs: [taskId]);
  }

  static Future<void> insertHistory(Map<String, dynamic> row) async {
    final db = await instance;
    await db.insert('history', row);
  }

  static Future<List<Map<String, dynamic>>> queryHistory() async {
    final db = await instance;
    return db.query('history', orderBy: 'time_created DESC', limit: 100);
  }
}
