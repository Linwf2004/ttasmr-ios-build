/// 对应 package:ttasmr/common/db.dart。
/// 源 APK 在 common/db.dart 里做 sqflite 初始化与建表，
/// 实际 SQL 封装在 utils/db_client.dart，这里保持同名入口。
import '../utils/db_client.dart';

class Db {
  Db._();

  static Future<void> init() async {
    await DbClient.createDownloadRecordTable();
  }

  static Future<void> insertSearch(String keyword) =>
      DbClient.insertSearchRecord(keyword);

  static Future<List<Map<String, dynamic>>> searchHistory() =>
      DbClient.querySearchRecord();

  static Future<void> clearSearch() => DbClient.clearSearchRecord();

  static Future<void> addHistory(Map<String, dynamic> row) =>
      DbClient.insertHistory(row);

  static Future<List<Map<String, dynamic>>> history() => DbClient.queryHistory();
}
