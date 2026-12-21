import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// 文件与内容的指纹。
///
/// 两个指纹解决两个不同问题，别混用：
/// - [ofBytes]：**完全重复**判定（同一个文件被导入了两次），字节级 SHA-256。
/// - [ofText]：**近似重复**判定（同一本书来自不同下载站，水印不同），
///   对清洗后的正文取 SHA-256，供 duplicate_links 表使用。
class FileFingerprint {
  FileFingerprint._();

  static String ofBytes(Uint8List bytes) => sha256.convert(bytes).toString();

  static String ofText(String text) => sha256.convert(utf8.encode(text)).toString();
}