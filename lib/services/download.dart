import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import '../common/global.dart';

/// 对应 package:ttasmr/services/download.dart。
///
/// 安卓端用 flutter_downloader（前台服务 + 通知栏进度）。
/// iOS 侧改为 dio 直连下载到沙盒 Documents/TTDownload：
///   - 少一个原生 pod，云构建更稳
///   - 目录语义与安卓一致（见 Global.downloadDir）
class DownloadService {
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(minutes: 10),
  ));

  static Future<void> init() async {
    // 目录预热，避免首次下载时目录不存在
    await Global.downloadDir();
  }

  /// 下载到 TTDownload 目录，返回本地绝对路径；失败返回 null。
  static Future<String?> download({
    required String url,
    required String fileName,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final dir = await Global.downloadDir();
    if (dir.isEmpty) return null;

    final saveDir = Directory(dir);
    if (!await saveDir.exists()) {
      await saveDir.create(recursive: true);
    }

    final savePath = p.join(dir, fileName);
    try {
      await _dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onProgress,
        options: Options(
          headers: {
            'User-Agent': 'ttasmr_app/4.3.3 (ios; flutter)',
            'Referer': 'https://www.bilibili.com',
          },
          followRedirects: true,
          receiveDataWhenStatusError: false,
        ),
      );
      return savePath;
    } on DioError {
      final f = File(savePath);
      if (await f.exists()) {
        await f.delete();
      }
      return null;
    }
  }

  /// 取消：调用方持有 CancelToken 时自行 cancel。
  static Future<void> deleteLocal(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  /// 已下载文件列表。
  static Future<List<FileSystemEntity>> listDownloaded() async {
    final dir = await Global.downloadDir();
    if (dir.isEmpty) return [];
    final d = Directory(dir);
    if (!await d.exists()) return [];
    return d.list().toList();
  }
}
