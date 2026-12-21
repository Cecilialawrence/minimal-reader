/// 一页在章节文本中的字符区间：[start, end)。
class PageSlot {
  const PageSlot(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start;

  bool contains(int offset) => offset >= start && offset < end;

  @override
  String toString() => 'PageSlot[$start, $end)';

  @override
  bool operator ==(Object other) =>
      other is PageSlot && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// 分页算法：把「怎么切」和「怎么量」解耦。
///
/// [measure] 负责回答「这段文字排出来多高」，由调用方注入：
/// UI 侧注入 TextPainter，测试里注入假的高度函数。
class Paginator {
  Paginator._();

  /// 切页。[maxHeight] 是可用高度，[measure] 返回某段文本的排版高度。
  ///
  /// 采用「基于上一页字数的倍增探测（galloping）+ 局部二分」：
  /// 避免在长章节中对剩余全文反复测量，将大章排版从近似 O(N²) 降为近似 O(N)。
  ///
  /// 不变量：
  /// - 页与页首尾相接，既不留缝也不重叠；
  /// - 所有页拼起来正好是原文；
  /// - 不在 UTF-16 代理对中间切断；
  /// - 即使 [maxHeight] 小于一行高度，也会每页推进至少一个完整码点，不会死循环。
  static List<PageSlot> layout(
    String text, {
    required double Function(String slice) measure,
    required double maxHeight,
    int minCharsPerPage = 1,
  }) {
    if (text.isEmpty) return const [PageSlot(0, 0)];

    final pages = <PageSlot>[];
    final total = text.length;
    var start = 0;
    var hint = 128;
    while (start < total) {
      final end = _fitEnd(
        text,
        start,
        total,
        measure,
        maxHeight,
        minCharsPerPage,
        hint,
      );
      pages.add(PageSlot(start, end));
      hint = (end - start).clamp(16, 4096);
      start = end;
    }
    return pages;
  }

  /// 调整切片边界，避免落在 UTF-16 高低代理对之间。
  static int _avoidSplitSurrogate(String text, int pos, {required bool up}) {
    if (pos <= 0 || pos >= text.length) return pos;
    final prev = text.codeUnitAt(pos - 1);
    final curr = text.codeUnitAt(pos);
    if (prev >= 0xD800 && prev <= 0xDBFF && curr >= 0xDC00 && curr <= 0xDFFF) {
      return up ? pos + 1 : pos - 1;
    }
    return pos;
  }

  static int _minEnd(String text, int start, int total) {
    final next = (start + 1).clamp(start + 1, total);
    return _avoidSplitSurrogate(text, next, up: true).clamp(start + 1, total);
  }

  /// 先用上一页长度 [hint] 指数探测缩小上界，再在紧凑区间内二分。
  static int _fitEnd(
    String text,
    int start,
    int total,
    double Function(String slice) measure,
    double maxHeight,
    int minCharsPerPage,
    int hint,
  ) {
    final floor = (start + minCharsPerPage).clamp(start + 1, total);
    var lo = floor;
    var hi = total;
    var best = -1;

    // 探测：从 hint 起步，尝试直接夹住 [lo, hi]
    var probe = (start + hint).clamp(floor, total);
    if (measure(text.substring(start, probe)) <= maxHeight) {
      best = probe;
      lo = probe + 1;
      var step = (probe - start).clamp(32, 4096);
      while (probe < total) {
        final next = (probe + step).clamp(probe + 1, total);
        if (measure(text.substring(start, next)) <= maxHeight) {
          best = next;
          lo = next + 1;
          probe = next;
          step *= 2;
        } else {
          hi = next - 1;
          break;
        }
      }
    } else {
      hi = probe - 1;
      // 若 hint 明显偏大（如极端小屏或超大字号），向下倍减快速收窄上界
      var step = (probe - start) >> 1;
      while (step >= minCharsPerPage && start + step >= floor) {
        final down = start + step;
        if (measure(text.substring(start, down)) <= maxHeight) {
          best = down;
          lo = down + 1;
          break;
        } else {
          hi = down - 1;
          step >>= 1;
        }
      }
    }

    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (measure(text.substring(start, mid)) <= maxHeight) {
        best = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }

    if (best < 0) {
      return _minEnd(text, start, total);
    }
    final safe = _avoidSplitSurrogate(text, best, up: false);
    if (safe <= start) {
      return _minEnd(text, start, total);
    }
    return safe;
  }
}
