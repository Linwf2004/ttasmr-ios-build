import 'dart:convert';
import 'package:crypto/crypto.dart';

/// 对应 package:ttasmr/utils/enc_dec.dart。
/// 源 APK 依赖 pointycastle + encrypt（AES/DES/RSA 符号齐全），
/// 这里提供最常用的摘要与 Base64；AES 在需要处直接用 encrypt 包。
class EncDec {
  EncDec._();

  static String md5Of(String s) => md5.convert(utf8.encode(s)).toString();

  static String sha1Of(String s) => sha1.convert(utf8.encode(s)).toString();

  static String sha256Of(String s) => sha256.convert(utf8.encode(s)).toString();

  static String base64EncodeStr(String s) => base64Encode(utf8.encode(s));

  static String base64DecodeStr(String s) =>
      utf8.decode(base64Decode(s), allowMalformed: true);

  /// 与服务端约定的请求签名（键名来自 libapp.so：sign / token / timestamp）。
  static String sign(Map<String, dynamic> params, String secret) {
    final keys = params.keys.toList()..sort();
    final raw = keys.map((k) => '$k=${params[k]}').join('&');
    return md5Of('$raw&secret=$secret');
  }
}
