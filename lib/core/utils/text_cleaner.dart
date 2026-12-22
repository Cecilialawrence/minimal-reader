/// 清洗结果：同时保留「清洗后每行起止 → 原始行号」的映射，
/// 供 `txt_parser` 将章节字符区间精确回溯到源文件真实字节偏移。
class CleanedText {
  const CleanedText({
    required this.text,
    required this.spans,
  });

  final String text;
  final List<CleanedLineSpan> spans;

  /// 查找清洗后偏移 [cleanOffset] 所属的原始行号（未命中返回末尾行）。
  int rawLineAt(int cleanOffset, int totalRawLines) {
    if (spans.isEmpty || totalRawLines <= 0) return 0;
    if (cleanOffset <= 0) return spans.first.rawLine;
    if (cleanOffset >= text.length) return totalRawLines;
    var lo = 0;
    var hi = spans.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (spans[mid].cleanEnd <= cleanOffset) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return spans[lo].rawLine;
  }

  /// 若 [cleanOffset] 落在某条保留行内部，返回该 span（用于单行超大文本降级切分）。
  CleanedLineSpan? spanAt(int cleanOffset) {
    if (spans.isEmpty || cleanOffset < 0 || cleanOffset >= text.length) {
      return null;
    }
    var lo = 0;
    var hi = spans.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (spans[mid].cleanEnd <= cleanOffset) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final s = spans[lo];
    return (cleanOffset >= s.cleanStart && cleanOffset < s.cleanEnd) ? s : null;
  }
}

class CleanedLineSpan {
  const CleanedLineSpan({
    required this.rawLine,
    required this.cleanStart,
    required this.cleanEnd,
  });

  final int rawLine;
  final int cleanStart;
  final int cleanEnd;
}

/// 正文清洗与采样。
///
/// 资源站下载的 TXT 开头普遍夹带下载站水印、免责声明、广告行。
/// 这些噪音会污染打标采样（实验 0 中已实证：开头 1500 字常被水印占满）。
class TextCleaner {
  TextCleaner._();

  static String _trimRightAndCr(String line) {
    var end = line.length;
    while (end > 0) {
      final c = line.codeUnitAt(end - 1);
      if (c == 0x20 || c == 0x09 || c == 0x0D || c == 0x3000) {
        end--;
      } else {
        break;
      }
    }
    return end == line.length ? line : line.substring(0, end);
  }

  static bool _isBlank(String line) {
    for (var i = 0; i < line.length; i++) {
      final c = line.codeUnitAt(i);
      if (c != 0x20 && c != 0x09 && c != 0x3000) return false;
    }
    return true;
  }

  static final List<RegExp> _noisePatterns = [
    // 明确网址 / 域名行（避免误杀普通短句中的单个词）
    RegExp(
      r'(https?://|www\.|[a-z0-9-]{2,}\.(?:com|org|net|cn|cc|xyz)(?:[/\s\]）】]|$))',
      caseSensitive: false,
    ),
    // 明确的下载站与免责声明（避免误杀「孙尚香」等正常正文人名/词汇）
    RegExp(
      r'(搜书吧|尚香书苑|爱阅书吧|万书网|笔趣阁|txt下载|免费下载|全本下载|'
      r'仅供交流学习|版权归原作者|请支持正版|如有侵权|整理制作|发布页|最新地址)',
      caseSensitive: false,
    ),
    // 下载站常见长 ASCII 分隔线（保留日轻常用的短场景分隔符如 ◇◇◇ / *** / ——）
    RegExp(r'^[ \t]*[-=#~_]{10,}[ \t]*$'),
    // 单行纯符号噪声（排除日文假名与对话引号，避免误删日轻假名台词或场景分隔）
    RegExp(r'^[^\u4e00-\u9fa5\u3040-\u30ffA-Za-z0-9「」『』◇＊\*—─]{12,}$'),
  ];

  /// 清除噪音行与多余空行，保留正文结构（统一 LF 换行）。
  static String clean(String text) => cleanWithLineMap(text).text;

  /// 清洗并返回行号映射，供导入阶段计算源文件真实字节区间。
  static CleanedText cleanWithLineMap(String text) {
    final buffer = StringBuffer();
    final spans = <CleanedLineSpan>[];
    final lines = text.split('\n');
    var lastWasBlank = false;
    var cursor = 0;

    for (var i = 0; i < lines.length; i++) {
      final trimmedRight = _trimRightAndCr(lines[i]);
      if (trimmedRight.isEmpty || _isBlank(trimmedRight)) {
        if (!lastWasBlank) {
          buffer.write('\n');
          spans.add(
            CleanedLineSpan(rawLine: i, cleanStart: cursor, cleanEnd: cursor + 1),
          );
          cursor += 1;
        }
        lastWasBlank = true;
        continue;
      }
      if (_isNoise(trimmedRight)) continue;
      buffer
        ..write(trimmedRight)
        ..write('\n');
      final len = trimmedRight.length + 1;
      spans.add(
        CleanedLineSpan(rawLine: i, cleanStart: cursor, cleanEnd: cursor + len),
      );
      cursor += len;
      lastWasBlank = false;
    }
    return CleanedText(text: buffer.toString(), spans: spans);
  }

  static bool _isNoise(String line) {
    final t = line.trim();
    if (t.length > 200) return false; // 长行几乎不可能是水印
    for (final p in _noisePatterns) {
      if (p.hasMatch(t)) return true;
    }
    return false;
  }

  /// 三段采样：开头 + 正文 30% 处 + 70% 处。
  static SampleSet sample(
    String text, {
    int headChars = 1500,
    int midChars = 500,
    int tailChars = 500,
    double midRatio = 0.3,
    double tailRatio = 0.7,
  }) {
    final cleaned = clean(text);
    if (cleaned.length <= headChars) {
      return SampleSet(head: cleaned, mid: '', tail: '');
    }
    final head = cleaned.substring(0, headChars);
    final midStart =
        (cleaned.length * midRatio).toInt().clamp(0, cleaned.length);
    final tailStart =
        (cleaned.length * tailRatio).toInt().clamp(0, cleaned.length);
    final mid = _slice(cleaned, midStart, midChars);
    final tail = _slice(cleaned, tailStart, tailChars);
    return SampleSet(head: head, mid: mid, tail: tail);
  }

  static String _slice(String s, int start, int len) {
    final end = (start + len) > s.length ? s.length : start + len;
    return s.substring(start, end);
  }
}

class SampleSet {
  const SampleSet({required this.head, required this.mid, required this.tail});

  final String head;
  final String mid;
  final String tail;

  String get combined => '$head\n$mid\n$tail';
}
