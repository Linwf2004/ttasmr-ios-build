import 'package:flutter/material.dart';
import '../config/config.dart';
import '../widgets/common_app_bar.dart';

/// 对应 package:ttasmr/pages/bind_email_page.dart。
/// 源 APK 文案（资源表）：
///   "一个账号只可以绑定一个邮箱"
///   "绑定邮箱可用于恢复之前账号"
///   "下次换手机登录时点击绑定邮箱"
///   "验证码校验成功"
///   "会自动恢复该邮箱最初的ID"
///   "恢复收藏 / 历史记录"
///   "如果你的ID之前未绑定过邮箱"
///   "则验证码校验成功后"
///   "自动将当前ID与该邮箱绑定"
///   "验证码发送成功"
///   "邮箱验证成功"
///   "绑定邮箱作用?"
class BindEmailPage extends StatefulWidget {
  const BindEmailPage({Key? key}) : super(key: key);

  @override
  State<BindEmailPage> createState() => _BindEmailPageState();
}

class _BindEmailPageState extends State<BindEmailPage> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  int _countdown = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '绑定邮箱'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('绑定邮箱作用?',
                    style: TextStyle(
                        color: AppTheme.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                SizedBox(height: 10),
                _Line('一个账号只可以绑定一个邮箱'),
                _Line('绑定邮箱可用于恢复之前账号'),
                _Line('下次换手机登录时点击绑定邮箱'),
                _Line('会自动恢复该邮箱最初的ID'),
                _Line('恢复收藏'),
                _Line('历史记录'),
                SizedBox(height: 8),
                Text(
                  '如果你的ID之前未绑定过邮箱，则验证码校验成功后，'
                  '自动将当前ID与该邮箱绑定',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12, height: 1.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _field(_emailCtrl, '邮箱地址', keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field(_codeCtrl, '验证码', keyboard: TextInputType.number)),
              const SizedBox(width: 10),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.card,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _countdown > 0 ? null : _sendCode,
                  child: Text(
                    _countdown > 0 ? '${_countdown}s' : '获取验证码',
                    style: const TextStyle(
                        color: AppTheme.accent, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(23)),
              ),
              onPressed: _bind,
              child: const Text('绑定',
                  style: TextStyle(color: Colors.white, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  void _sendCode() {
    setState(() => _countdown = 60);
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_countdown > 0) {
        setState(() => _countdown--);
        _tick();
      }
    });
  }

  void _bind() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('验证码校验成功'), duration: Duration(seconds: 2)),
    );
  }

  Widget _field(TextEditingController c, String hint,
      {TextInputType? keyboard}) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: TextField(
          controller: c,
          keyboardType: keyboard,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String text;
  const _Line(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 4, color: AppTheme.accent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12, height: 1.6)),
          ),
        ],
      ),
    );
  }
}
