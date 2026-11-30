import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/edit_page.dart（编辑资料）。
class EditPage extends StatefulWidget {
  const EditPage({Key? key}) : super(key: key);

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  final _nameCtrl = TextEditingController();
  int _sex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(
        title: '编辑资料',
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('保存',
                style: TextStyle(color: AppTheme.accent, fontSize: 14)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                ClipOval(
                  child: Image.asset('logos/common/sex-male.png',
                      width: 84, height: 84, fit: BoxFit.cover),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _label('昵称'),
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '点击昵称即可更改',
                  hintStyle:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _label('性别'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: RadioListTile<int>(
                    value: 1,
                    groupValue: _sex,
                    onChanged: (v) => setState(() => _sex = v ?? 1),
                    activeColor: AppTheme.accent,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('男',
                        style: TextStyle(
                            color: AppTheme.textPrimary, fontSize: 14)),
                  ),
                ),
                Expanded(
                  child: RadioListTile<int>(
                    value: 2,
                    groupValue: _sex,
                    onChanged: (v) => setState(() => _sex = v ?? 2),
                    activeColor: AppTheme.accent,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('女',
                        style: TextStyle(
                            color: AppTheme.textPrimary, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('性别即可更改资料',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      );
}
