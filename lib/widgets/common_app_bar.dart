import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/widgets/common_app_bar.dart。
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? leading;

  const CommonAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.showBack = true,
    this.leading,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.bg,
      elevation: 0,
      centerTitle: true,
      title: Text(title),
      automaticallyImplyLeading: showBack,
      leading: leading,
      actions: actions,
    );
  }
}
