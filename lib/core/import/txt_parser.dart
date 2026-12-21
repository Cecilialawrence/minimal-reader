import 'dart:typed_data';

import '../parser/chapter_splitter.dart';
import '../parser/encoding_detector.dart';
import '../utils/text_cleaner.dart';
import 'file_fingerprint.dart';

/// 一章的定位信息。
///
/// - [charStart]/[charEnd]：**清洗后全文**中的字符区间（全量加载与测试切片用）。
/// - [byteStart]/[byteEnd]：**原始源文件字节流**中的真实字节区间 `[byteStart, byteEnd)`，
///   可直接用于 `RandomAccessFile` / SAF `readRange` 按章懒加载。
class ParsedChapter {
  const ParsedChapter({
    required this.title,
    required this.charStart,
    required this.charEnd,
    required this.byteStart,
    required this.byteEnd,
  });

  final String title;
  final int charStart;
  final int charEnd;
  final int byteStart;
  final int byteEnd;
}

/// 一本 TXT 的解析结果。刻意只用可跨 isolate 传递的基本类型。
class ParsedBook {
  const ParsedBook({
    required this.encodingLabel,
    required this.uncertain,
    required this.note,
    required this.charLength,
    required this.contentHash,
    required this.chapters,
  });

  final String encodingLabel;
  final bool uncertain;
  final String note;

  /// 清洗后正文字符数，作为 wordCount 的近似。
  final int charLength;

  /// 清洗后正文的 SHA-256，供「同书不同水印/编码」的疑似重复判定。
  final String contentHash;

  final List<ParsedChapter> chapters;
}

/// 解析 TXT 字节。**顶层函数**，因为要直接丢进 `Isolate.run`。
///
/// 通过扫描原始字节流中的换行符建立「原始行号 → 真实字节起点」索引，
/// 再与 [TextCleaner.cleanWithLineMap] 对齐，确保即使存在 BOM、CRLF、
/// 连续空行或被删除的水印行，章节 `byteStart/byteEnd` 仍精确指向原始文件位置。
ParsedBook parseTxtBytes(Uint8List bytes, {String? forceEncoding}) {
  final encoding = EncodingDetector.detect(bytes, forceEncoding: forceEncoding);
  final cleaned = TextCleaner.cleanWithLineMap(encoding.text);
  final split = ChapterSplitter.split(cleaned.text);

  final lineByteStarts = _rawLineByteStarts(
    bytes,
    encoding.bomLength,
    encoding.encoding,
  );
  final totalBytes = bytes.length;

  int toRawByte(int cleanOffset) {
    if (cleanOffset <= 0) return encoding.bomLength.clamp(0, totalBytes);
    if (cleanOffset >= cleaned.text.length) return totalBytes;

    final span = cleaned.spanAt(cleanOffset);
    if (span == null || cleanOffset == span.cleanStart) {
      final rawLine = cleaned.rawLineAt(cleanOffset, lineByteStarts.length);
      if (rawLine >= lineByteStarts.length) return totalBytes;
      return lineByteStarts[rawLine];
    }

    // 落在单条保留行内部（如无换行的超长文本降级定长切分）
    final rawLine = span.rawLine;
    final lineStart =
        rawLine < lineByteStarts.length ? lineByteStarts[rawLine] : totalBytes;
    final lineEnd = rawLine + 1 < lineByteStarts.length
        ? lineByteStarts[rawLine + 1]
        : totalBytes;
    final subLen = cleanOffset - span.cleanStart;
    final prefix = cleaned.text.substring(span.cleanStart, cleanOffset);
    final delta = EncodingDetector.charToByteOffsets(
          prefix,
          [subLen],
          encoding: encoding.encoding,
        )[subLen] ??
        0;
    return (lineStart + delta).clamp(lineStart, lineEnd);
  }

  final chapters = <ParsedChapter>[
    for (final c in split.chapters)
      () {
        final bStart = toRawByte(c.charStart);
        final bEnd = toRawByte(c.charEnd).clamp(bStart, totalBytes);
        return ParsedChapter(
          title: c.title,
          charStart: c.charStart,
          charEnd: c.charEnd,
          byteStart: bStart,
          byteEnd: bEnd,
        );
      }(),
  ];

  return ParsedBook(
    encodingLabel: encoding.encoding.label,
    uncertain: encoding.uncertain,
    note: split.note,
    charLength: cleaned.text.length,
    contentHash: FileFingerprint.ofText(cleaned.text),
    chapters: chapters,
  );
}

/// 扫描原始字节流，记录每一行在原始文件（含 BOM）中的起始字节偏移。
///
/// UTF-8 / GBK / GB18030 / BIG5 中 `0x0A`（`\n`）绝不会作为多字节字符的尾字节出现；
/// UTF-16 按 2 字节对齐扫描 `0x0A 0x00`（LE）或 `0x00 0x0A`（BE）。
List<int> _rawLineByteStarts(
  Uint8List bytes,
  int bomLength,
  TextEncoding encoding,
) {
  final starts = <int>[bomLength];
  if (encoding == TextEncoding.utf16le) {
    for (var i = bomLength; i + 1 < bytes.length; i += 2) {
      if (bytes[i] == 0x0A && bytes[i + 1] == 0x00) {
        starts.add(i + 2);
      }
    }
    return starts;
  }
  if (encoding == TextEncoding.utf16be) {
    for (var i = bomLength; i + 1 < bytes.length; i += 2) {
      if (bytes[i] == 0x00 && bytes[i + 1] == 0x0A) {
        starts.add(i + 2);
      }
    }
    return starts;
  }
  for (var i = bomLength; i < bytes.length; i++) {
    if (bytes[i] == 0x0A) {
      starts.add(i + 1);
    }
  }
  return starts;
}
