// 探针：验证「章节字符区间」与「源文件字节位置」到底对不对得上。
//
// 结论（2026-11-13 实测 26 本真书）：
//   - 章节区间建立在**清洗后**文本上，与源文件偏移无关（《柯南》漂移 82956 字符）。
//   - charToByteOffsets 只按 UTF-8 换算，对 gb18030 源文件错位（《地错》误差 1076502 字节）。
//   因此 chapters 必须同时存 char 区间与「按源编码换算」的 byte 区间。
//
// 用法：dart run tool/probe_offsets.dart [目录]

import 'dart:io';

import 'package:enough_convert/gbk.dart';
import 'package:minimal_reader/core/parser/chapter_splitter.dart';
import 'package:minimal_reader/core/parser/encoding_detector.dart';
import 'package:minimal_reader/core/utils/text_cleaner.dart';

void main(List<String> args) {
  final dirPath = args.isNotEmpty ? args[0] : 'scripts/experiment0/books';
  final dir = Directory(dirPath);
  if (!dir.existsSync()) {
    stderr.writeln('目录不存在：$dirPath');
    exit(1);
  }

  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.txt'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  stdout.writeln([
    '文件'.padRight(26),
    '编码'.padRight(11),
    '原文字符'.padRight(10),
    '清洗后字符'.padRight(12),
    '偏移漂移'.padRight(10),
    'UTF8字节偏移'.padRight(14),
    '真实字节'.padRight(12),
    '误差',
  ].join());
  stdout.writeln('-' * 120);

  var driftMax = 0;
  var gbkChecked = 0;
  var gbkMaxErr = 0;

  for (final f in files) {
    final bytes = f.readAsBytesSync();
    final result = EncodingDetector.detect(bytes);
    final cleaned = TextCleaner.clean(result.text);
    final split = ChapterSplitter.split(cleaned);
    if (split.chapters.isEmpty) continue;

    // 取中间那一章，避免首章/末章的特殊情况
    final mid = split.chapters[split.chapters.length ~/ 2];

    // 漂移 = 章节标题在原文中的真实位置 - 清洗后文本里的 charStart
    final titleAt = result.text.indexOf(mid.title);
    final drift = titleAt >= 0 ? titleAt - mid.charStart : -1;
    if (drift >= 0 && drift > driftMax) driftMax = drift;

    // 按现有 API（UTF-8 长度）换算的字节偏移
    final utf8Start = EncodingDetector.charToByteOffsets(
      cleaned,
      [mid.charStart],
    )[mid.charStart] ?? -1;

    // 真实源文件字节位置：按源编码把前缀重新编码一次得到长度
    int? realStart;
    if (result.encoding == TextEncoding.gb18030) {
      try {
        realStart = gbk.encode(cleaned.substring(0, mid.charStart)).length;
      } catch (_) {
        realStart = null;
      }
    } else {
      realStart = utf8Start; // UTF-8 系列：真实字节 == UTF-8 长度，自检用
    }

    final err = (realStart != null && utf8Start >= 0)
        ? (utf8Start - realStart).abs()
        : -1;
    if (result.encoding == TextEncoding.gb18030 && err >= 0) {
      gbkChecked++;
      if (err > gbkMaxErr) gbkMaxErr = err;
    }

    stdout.writeln([
      _cut(_baseName(f.path), 24).padRight(26),
      result.encoding.label.padRight(11),
      '${result.text.length}'.padRight(10),
      '${cleaned.length}'.padRight(12),
      '$drift'.padRight(10),
      '$utf8Start'.padRight(14),
      '${realStart ?? '-'}'.padRight(12),
      '$err',
    ].join());
  }

  stdout.writeln('-' * 120);
  stdout.writeln('清洗导致的最大偏移漂移：$driftMax 字符');
  stdout.writeln(
      'GB18030 文件用 UTF-8 换算的最大字节误差：$gbkMaxErr 字节（检查了 $gbkChecked 本）');
  if (gbkMaxErr > 0) {
    stdout.writeln('\n⚠️ 结论：charToByteOffsets 对非 UTF-8 源文件不能用，'
        '章节字节区间必须按源文件真实编码换算。');
  }
}

String _baseName(String path) {
  final i = path.lastIndexOf(Platform.pathSeparator);
  return i < 0 ? path : path.substring(i + 1);
}

String _cut(String s, int n) => s.length <= n ? s : '${s.substring(0, n)}…';