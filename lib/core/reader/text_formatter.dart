/// 中文阅读正文排版格式化（纯 Dart）。
///
/// 参照静读天下（Moon+ Reader）的中文排版规范：
/// - 去除多余空行（段间留白交由渲染层的 `paragraphSpacing` 统一控制，避免忽大忽小）；
/// - 统一规范段首空两格（`\u3000\u3000`），不修改数据库中的原始字节索引；
/// - 章节首行标题与场景分隔线（如 `◇ ◇ ◇`）不缩进。
class TextFormatter {
  TextFormatter._();

  static const String _cjkIndent = '\u3000\u3000';
  static final RegExp _leadingWs = RegExp(r'^[ \t\u3000]+');
  static final RegExp _dividerLine = RegExp(r'^[◇＊\*—─·\-=~# ]+$');

  /// 规范章节正文段落：合并多余空行，按 [indent] 统一段首空两格。
  static String formatChapter(
    String raw, {
    required bool indent,
    String? chapterTitle,
    bool collapseBlankLines = true,
  }) {
    if (raw.isEmpty) return raw;
    final titleNorm = chapterTitle?.trim();
    final lines = raw.split('\n');
    final out = <String>[];
    var seenNonEmpty = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final stripped = line.replaceFirst(_leadingWs, '').trimRight();
      if (stripped.isEmpty) {
        if (!collapseBlankLines) out.add('');
        continue;
      }
      final isFirstTitle = !seenNonEmpty &&
          titleNorm != null &&
          titleNorm.isNotEmpty &&
          stripped == titleNorm;
      seenNonEmpty = true;

      if (!indent || isFirstTitle || _dividerLine.hasMatch(stripped)) {
        out.add(stripped);
      } else {
        out.add('$_cjkIndent$stripped');
      }
    }
    return out.join('\n');
  }

  /// 是否为场景分隔线（居中显示、不做两端拉伸）。
  static bool isDividerLine(String line) => _dividerLine.hasMatch(line.trim());
}
