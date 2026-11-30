import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/dialog/common_dialog.dart + widgets/Dialogs.dart。
class CommonDialog extends StatelessWidget {
  final String? title;
  final String? content;
  final String cancelText;
  final String confirmText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const CommonDialog({
    Key? key,
    this.title,
    this.content,
    this.cancelText = '取消',
    this.confirmText = '确定',
    this.onConfirm,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null && title!.isNotEmpty)
              Text(
                title!,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (content != null && content!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                content!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: onCancel ?? () => Navigator.pop(context),
                    child: Text(cancelText,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: onConfirm ?? () => Navigator.pop(context),
                    child: Text(confirmText,
                        style: const TextStyle(
                            color: AppTheme.accent, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
