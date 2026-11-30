import 'package:flutter/material.dart';

/// 对应 package:ttasmr/utils/util.dart。
class Util {
  Util._();

  /// 时间戳（秒 / 毫秒混用）转可读文本。
  static String timeText(int? ts) {
    if (ts == null || ts <= 0) return '';
    final ms = ts > 1000000000000 ? ts : ts * 1000;
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
    if (diff.inDays < 1) return '${diff.inHours} 小时前';
    if (diff.inDays < 30) return '${diff.inDays} 天前';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  /// 秒数转 mm:ss / h:mm:ss。
  static String duration(int? seconds) {
    if (seconds == null || seconds <= 0) return '0:00';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// 数字缩写（1.2万）。
  static String count(int? n) {
    if (n == null) return '0';
    if (n >= 10000) return '${(n / 10000).toStringAsFixed(1)}万';
    return '$n';
  }

  /// 昵称/评论脱敏。
  static String mask(String? s) {
    if (s == null || s.isEmpty) return '';
    if (s.length <= 2) return s;
    return s[0] + '*' * (s.length - 2) + s[s.length - 1];
  }

  /// 简单 toast（对应安卓 Toast，iOS 用 SnackBar 等价）。
  static void toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF2A2A32),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
