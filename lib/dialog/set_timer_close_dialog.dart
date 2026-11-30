import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/dialog/set_timer_close_dialog.dart。
/// 安卓端由 TimerCloseReceiver 落地，iOS 走原生 setTimerClose。
class SetTimerCloseDialog extends StatefulWidget {
  const SetTimerCloseDialog({Key? key}) : super(key: key);

  @override
  State<SetTimerCloseDialog> createState() => _SetTimerCloseDialogState();
}

class _SetTimerCloseDialogState extends State<SetTimerCloseDialog> {
  int _minutes = 30;
  static const _options = [15, 30, 45, 60, 90, 120];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('定时关闭',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _options.map((m) {
                final active = m == _minutes;
                return GestureDetector(
                  onTap: () => setState(() => _minutes = m),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? AppTheme.accent : AppTheme.bg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '$m 分钟',
                      style: TextStyle(
                        color: active ? Colors.white : AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定',
                        style: TextStyle(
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
