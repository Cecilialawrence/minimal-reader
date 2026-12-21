import 'paginator.dart';

/// 阅读位置的定位与双锚点校正（章节标题 + 章内文本指纹）。
class ReadingPosition {
  ReadingPosition._();

  /// 双锚点第一步：恢复章节索引。
  ///
  /// 若 [savedIndex] 处标题与 [anchorTitle] 一致（或无锚点），直接采用；
  /// 否则说明分章规则或文件发生变化，在 [titles] 中寻找离 [savedIndex] 最近的同名章节；
  /// 找不到则夹紧回落到 [savedIndex]。
  static int resolveChapterIndex(
    List<String> titles,
    int savedIndex,
    String? anchorTitle,
  ) {
    if (titles.isEmpty) return 0;
    final safe = savedIndex.clamp(0, titles.length - 1);
    final target = anchorTitle?.trim();
    if (target == null || target.isEmpty) return safe;
    if (titles[safe].trim() == target) return safe;

    var best = -1;
    var bestDist = titles.length + 1;
    for (var i = 0; i < titles.length; i++) {
      if (titles[i].trim() == target) {
        final dist = (i - safe).abs();
        if (dist < bestDist) {
          bestDist = dist;
          best = i;
        }
      }
    }
    return best >= 0 ? best : safe;
  }

  /// 找到包含 [offset] 的页；越界时返回边界页而不是抛异常。
  static int pageOfOffset(List<PageSlot> pages, int offset) {
    if (pages.isEmpty) return 0;
    if (offset <= pages.first.start) return 0;
    if (offset >= pages.last.end) return pages.length - 1;

    var lo = 0;
    var hi = pages.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (pages[mid].end <= offset) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  /// 从 [offset] **向后**抽取 [length] 个非空白字符作为指纹。
  static String? extractAnchor(
    String chapterText,
    int offset, {
    int length = 20,
    int minLength = 8,
  }) {
    if (chapterText.isEmpty) return null;
    final start = offset.clamp(0, chapterText.length);
    final buffer = StringBuffer();
    for (var i = start; i < chapterText.length && buffer.length < length; i++) {
      final ch = chapterText[i];
      if (ch.trim().isEmpty) continue;
      buffer.write(ch);
    }
    final anchor = buffer.toString();
    return anchor.length >= minLength ? anchor : null;
  }

  /// 双锚点第二步：恢复章内偏移（偏移优先，锚点校验）。
  static int resolveOffset(String chapterText, int fallback, String? anchor) {
    final safeFallback = fallback.clamp(0, chapterText.length);
    if (anchor == null || anchor.isEmpty) return safeFallback;

    if (_matchesAt(chapterText, safeFallback, anchor)) return safeFallback;

    final found = indexOfIgnoringWhitespace(chapterText, anchor);
    return found >= 0 ? found : safeFallback;
  }

  static bool _matchesAt(String text, int offset, String anchor) {
    final buffer = StringBuffer();
    for (var i = offset; i < text.length && buffer.length < anchor.length; i++) {
      final ch = text[i];
      if (ch.trim().isEmpty) continue;
      buffer.write(ch);
    }
    return buffer.toString().startsWith(anchor);
  }

  /// 忽略空白做子串搜索，命中时返回**原文**中的下标。
  static int indexOfIgnoringWhitespace(String text, String needle) {
    if (needle.isEmpty) return -1;
    final stripped = StringBuffer();
    final originalIndex = <int>[];
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch.trim().isEmpty) continue;
      stripped.write(ch);
      originalIndex.add(i);
    }
    final pos = stripped.toString().indexOf(needle);
    if (pos < 0) return -1;
    return originalIndex[pos];
  }
}
