import 'package:flutter/material.dart';

/// 对应 package:ttasmr/widgets/Dialogs.dart（小写 dialogs.dart 与之并存于源工程，
/// 说明原项目有两个同名文件；这里保留 Dialogs 大写版本作为通用弹窗集合）。
class Dialogs {
  Dialogs._();

  /// 通用确认框。
  static Future<bool?> confirm(
    BuildContext context, {
    String title = '提示',
    String? content,
    String cancelText = '取消',
    String confirmText = '确定',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(color: Color(0xFFEDEDED), fontSize: 16)),
        content: content == null
            ? null
            : Text(content,
                style: const TextStyle(
                    color: Color(0xFF9A9AA2), fontSize: 13, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelText,
                style: const TextStyle(color: Color(0xFF9A9AA2), fontSize: 14)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmText,
                style: const TextStyle(color: Color(0xFFEF8FA6), fontSize: 14)),
          ),
        ],
      ),
    );
  }

  /// 底部操作单。
  static Future<int?> actionSheet(BuildContext context, List<String> items) {
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF1E1E24),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            items.length,
            (i) => ListTile(
              title: Text(items[i],
                  style: const TextStyle(
                      color: Color(0xFFEDEDED), fontSize: 14)),
              onTap: () => Navigator.pop(context, i),
            ),
          ),
        ),
      ),
    );
  }
}

/// 兼容直接 import 时的 widget 用法。
class DialogsWidget extends StatelessWidget {
  const DialogsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
