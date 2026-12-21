import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/data/database.dart';
import '../core/data/vocab_loader.dart';
import '../core/parser/encoding_detector.dart';
import '../core/tagging/feature_extractor.dart';
import '../core/tagging/tag_models.dart';
import '../core/utils/text_cleaner.dart';
import 'saf_bridge.dart';

/// 解码 + 清洗。**顶层函数**：既能进 isolate，也能被测试直接调用。
String decodeAndClean(
  Uint8List bytes, {
  String? forceEncoding,
  bool stripBom = true,
}) {
  final enc = TextEncoding.fromLabel(forceEncoding);
  if (forceEncoding != null &&
      forceEncoding.isNotEmpty &&
      enc != TextEncoding.unknown) {
    return TextCleaner.clean(
      EncodingDetector.decodeSlice(bytes, enc, stripBom: stripBom),
    );
  }
  final detected = EncodingDetector.detect(bytes);
  return TextCleaner.clean(detected.text);
}

/// 打开一本书的清洗后全文（用于旧版 `indexVersion < 2` 或兜底回退）。
/// 会沿用 `book.encoding`（用户手动切换编码后立即生效）。
Future<String> loadBookText(Book book) async {
  final bytes = await readBookBytes(book);
  final encoding = book.encoding;
  return Isolate.run(() => decodeAndClean(bytes, forceEncoding: encoding));
}

/// 按章懒加载正文：只读取 `[chapter.byteStart, chapter.byteEnd)` 字节区间。
///
/// 仅适用于 `book.indexVersion >= 2`（`byteStart/byteEnd` 为源文件真实偏移）。
/// 50MB TXT 打开时只读取约十几 KB，避免全量入内存导致的 OOM 与卡顿。
Future<String> loadChapterText(Book book, Chapter chapter) async {
  final length = chapter.byteEnd - chapter.byteStart;
  if (length <= 0) return '';
  final bytes = await readBookRange(book, chapter.byteStart, length);
  final encoding = book.encoding;
  final stripBom = chapter.byteStart == 0;
  if (bytes.length <= 16 * 1024) {
    return decodeAndClean(bytes, forceEncoding: encoding, stripBom: stripBom);
  }
  return Isolate.run(
    () => decodeAndClean(bytes, forceEncoding: encoding, stripBom: stripBom),
  );
}

/// 为 AI 打标提取三段采样与特征词每万字密度。
///
/// - 小文件（≤ 1 MB）：直接全量解码，在 isolate 内采样并统计全书特征词；
/// - 大文件（> 1 MB，例如 50 MB TXT）：按字节区间懒读开头 / 30% / 70% 三段，
///   以及最多 3 MB（首/中/后各 1 MB）特征扫描样本，避免后台打标触发 OOM。
Future<TaggingInput> loadBookSampleInput(Book book, VocabData vocab) async {
  const smallFileLimit = 1024 * 1024;
  final cfg = vocab.sampling;
  final enc = TextEncoding.fromLabel(book.encoding);

  if (book.fileSize <= smallFileLimit) {
    final text = await loadBookText(book);
    final bookId = book.id;
    final title = book.title;
    final author = book.author;
    final wordCount = book.wordCount > 0 ? book.wordCount : text.length;
    if (text.length <= 32 * 1024) {
      return _buildInputFromFullText(
        bookId: bookId,
        title: title,
        author: author,
        wordCount: wordCount,
        text: text,
        vocab: vocab,
      );
    }
    return Isolate.run(
      () => _buildInputFromFullText(
        bookId: bookId,
        title: title,
        author: author,
        wordCount: wordCount,
        text: text,
        vocab: vocab,
      ),
    );
  }

  final fileSize = book.fileSize;
  int align(int offset) {
    final clamped = offset.clamp(0, math.max(0, fileSize - 1)).toInt();
    if (enc == TextEncoding.utf16le || enc == TextEncoding.utf16be) {
      return clamped & ~1;
    }
    return clamped;
  }

  const chunkBytes = 1024 * 1024;
  final headBytesLen = math.min(fileSize, math.max(chunkBytes, cfg.headChars * 4));
  final midOffset = align((fileSize * cfg.midRatio).floor());
  final tailOffset = align((fileSize * cfg.tailRatio).floor());

  final headBytes = await readBookRange(book, 0, headBytesLen);
  final midBytes = await readBookRange(book, midOffset, math.min(chunkBytes, fileSize - midOffset));
  final tailBytes = await readBookRange(book, tailOffset, math.min(chunkBytes, fileSize - tailOffset));

  final bookId = book.id;
  final title = book.title;
  final author = book.author;
  final wordCount = book.wordCount > 0 ? book.wordCount : (fileSize ~/ 3);
  final encodingLabel = book.encoding;

  return Isolate.run(
    () => _buildInputFromSlices(
      bookId: bookId,
      title: title,
      author: author,
      wordCount: wordCount,
      encodingLabel: encodingLabel,
      headBytes: headBytes,
      midBytes: midBytes,
      tailBytes: tailBytes,
      vocab: vocab,
    ),
  );
}

TaggingInput _buildInputFromFullText({
  required int bookId,
  required String title,
  required String? author,
  required int wordCount,
  required String text,
  required VocabData vocab,
}) {
  final samples = TextSampler.sample(text, vocab.sampling);
  final feat = FeatureExtractor.extract(text, vocab);
  return TaggingInput(
    bookId: bookId,
    title: title,
    author: author,
    textLength: wordCount,
    scannedChars: feat.scannedChars,
    samples: samples,
    featureStats: feat.stats,
    isFragment: TextSampler.isLikelyFragment(title, wordCount),
  );
}

TaggingInput _buildInputFromSlices({
  required int bookId,
  required String title,
  required String? author,
  required int wordCount,
  required String encodingLabel,
  required Uint8List headBytes,
  required Uint8List midBytes,
  required Uint8List tailBytes,
  required VocabData vocab,
}) {
  final cfg = vocab.sampling;
  final headFull = decodeAndClean(headBytes, forceEncoding: encodingLabel, stripBom: true);
  final midFull = _trimBrokenEdges(
    decodeAndClean(midBytes, forceEncoding: encodingLabel, stripBom: false),
  );
  final tailFull = _trimBrokenEdges(
    decodeAndClean(tailBytes, forceEncoding: encodingLabel, stripBom: false),
  );

  final samples = TextSamples(
    head: _takePrefix(headFull, cfg.headChars),
    mid: _takePrefix(midFull, cfg.midChars),
    tail: _takePrefix(tailFull, cfg.tailChars),
    isShort: false,
  );
  final combined = '$headFull\n$midFull\n$tailFull';
  final feat = FeatureExtractor.extract(combined, vocab);
  return TaggingInput(
    bookId: bookId,
    title: title,
    author: author,
    textLength: wordCount,
    scannedChars: feat.scannedChars,
    samples: samples,
    featureStats: feat.stats,
    isFragment: TextSampler.isLikelyFragment(title, wordCount),
  );
}

String _takePrefix(String text, int maxChars) {
  if (text.length <= maxChars) return text;
  var end = maxChars;
  // 避免在 UTF-16 代理对中间截断
  if (end > 0 && end < text.length) {
    final code = text.codeUnitAt(end - 1);
    if (code >= 0xD800 && code <= 0xDBFF) end--;
  }
  return text.substring(0, end);
}

String _trimBrokenEdges(String text) {
  var start = 0;
  var end = text.length;
  while (start < end && text.codeUnitAt(start) == 0xFFFD) {
    start++;
  }
  while (end > start && text.codeUnitAt(end - 1) == 0xFFFD) {
    end--;
  }
  return (start == 0 && end == text.length) ? text : text.substring(start, end);
}

/// 按平台读原始全文字节：Android 走 SAF URI，桌面走本地路径。
Future<Uint8List> readBookBytes(Book book) async {
  final uri = book.fileUri;
  if (uri != null && uri.isNotEmpty) {
    return SafBridge.readBytes(uri);
  }
  final file = File(book.filePath);
  if (!file.existsSync()) {
    throw StateError('源文件已不存在：${book.filePath}');
  }
  return file.readAsBytes();
}

/// 按平台读指定字节区间 `[offset, offset + length)`。
Future<Uint8List> readBookRange(Book book, int offset, int length) async {
  if (length <= 0) return Uint8List(0);
  final uri = book.fileUri;
  if (uri != null && uri.isNotEmpty) {
    return SafBridge.readRange(uri, offset, length);
  }
  final file = File(book.filePath);
  if (!file.existsSync()) {
    throw StateError('源文件已不存在：${book.filePath}');
  }
  final raf = await file.open(mode: FileMode.read);
  try {
    final fileLen = await raf.length();
    if (offset >= fileLen) return Uint8List(0);
    final safeLen = (offset + length > fileLen) ? (fileLen - offset) : length;
    await raf.setPosition(offset);
    return await raf.read(safeLen);
  } finally {
    await raf.close();
  }
}
