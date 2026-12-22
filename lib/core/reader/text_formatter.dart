/// 中文阅读正文排版格式化（纯 Dart）。
///
/// 在渲染层统一规范段首空两格（`\u3000\u3000`），不修改数据库中的原始字节索引。
class TextFormatter {
  TextFormatter._();

  static const String _cjkIndent = '\u3000\u3000';
  static final RegExp _leadingWs = RegExp(r'^[ \t\u3000]+');
  static final RegExp _dividerLine = RegExp(r'^[◇＊\*—─·\-=~# ]+$');

  /// 规范章节正文段落：
  /// - [indent] 为 true 时，所有普通正文段统一段首空两格（两个全角空格）；
  /// - 章节首行标题（若与 [chapterTitle] 匹配）以及场景分隔线（如 `◇ ◇ ◇`）不缩进；
  /// - 保留空行段落间距，不丢字。
  static String formatChapter(
    String raw, {
    required bool indent,
    String? chapterTitle,
  }) {
    if (!indent || raw.isEmpty) return raw;
    final titleNorm = chapterTitle?.trim();
    final lines = raw.split('\n');
    final buf = StringBuffer();
    var seenNonEmpty = false;

    for (var i = 0; i < lines.length; i++) {
      if (i > 0) buf.write('\n');
      final line = lines[i];
      final stripped = line.replaceFirst(_leadingWs, '');
      if (stripped.isEmpty) {
        continue;
      }
      final isFirstTitle = !seenNonEmpty &&
          titleNorm != null &&
          titleNorm.isNotEmpty &&
          stripped.trim() == titleNorm;
      seenNonEmpty = true;

      if (isFirstTitle || _dividerLine.hasMatch(stripped)) {
        buf.write(stripped);
      } else {
        buf
          ..write(_cjkIndent)
          ..write(stripped);
      }
    }
    return buf.toString();
  }
}
