import 'package:flutter/material.dart';

/// 对应 package:ttasmr/extension/extension.dart。
extension WidgetExt on Widget {
  Widget get padding8 => Padding(padding: const EdgeInsets.all(8), child: this);
  Widget paddingAll(double v) => Padding(padding: EdgeInsets.all(v), child: this);
  Widget paddingHorizontal(double v) =>
      Padding(padding: EdgeInsets.symmetric(horizontal: v), child: this);
  Widget get expanded => Expanded(child: this);
  Widget get center => Center(child: this);
}

extension StringExt on String {
  bool get isUrl => startsWith('http://') || startsWith('https://');
  bool get isEmail => RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(this);
}

extension IntExt on int {
  Duration get seconds => Duration(seconds: this);
  Duration get minutes => Duration(minutes: this);
}

extension DateTimeExt on DateTime {
  String get ymd =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
