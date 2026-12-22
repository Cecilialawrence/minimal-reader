/// 章节草稿：以字符区间表示，字节区间由调用方换算。
class ChapterDraft {
  const ChapterDraft({
    required this.title,
    required this.charStart,
    required this.charEnd,
  });

  final String title;
  final int charStart;
  final int charEnd;

  int get charLength => charEnd - charStart;
}

class SplitResult {
  const SplitResult({
    required this.chapters,
    required this.fallbackUsed,
    required this.note,
  });

  final List<ChapterDraft> chapters;

  /// true 表示未识别出章节结构，已按定长切分。
  final bool fallbackUsed;

  final String note;
}

/// 中文 TXT 分章。
///
/// 设计取舍：分章是“尽力而为”的能力，识别失败必须降级而不是失败。
/// 一本打不开的书比一本章节粗糙的书严重得多。
class ChapterSplitter {
  ChapterSplitter._();

  static final RegExp _leadingTrim = RegExp(r'^[ \t　#◆◇★☆●○■□]+');

  /// 卷标题判断：孤立卷标（如「第一卷」「Vol.2」）应归属下一章开头，而非并入上一章末尾。
  static final RegExp _volumeHeader = RegExp(
    r'^(?:[【\[（(]?第[ \t]*[0-9零〇一二三四五六七八九十百千万两]{1,12}[ \t]*卷|Vol(?:ume)?\.?[ \t]*\d+)',
    caseSensitive: false,
  );

  /// 按优先级排列的章节标题模式。行首锚定，避免正文中的“第三章”误命中。
  static final List<RegExp> _titlePatterns = [
    // 卷名 : 第X章/话（综漫/无限流/日轻常见："咒術回戰 : 第1章 xxx"）
    RegExp(
      r'^[ \t　]*[^\s:：「『“"]{1,12}[ \t]*[:：][ \t]*第[ \t]*[0-9零〇一二三四五六七八九十百千万两]{1,12}[ \t]*[章节回话幕节][^\n]{0,40}$',
      multiLine: true,
    ),
    // 标准中文及日轻章节/卷/话/幕（支持前导装饰符 ◆☆【 等）
    RegExp(
      r'^[ \t　]*[◆◇★☆●○■□【\[（(]?[ \t]*#{0,3}[ \t]*第[ \t]*[0-9零〇一二三四五六七八九十百千万两]{1,12}[ \t]*[章节回卷集部篇话幕节折讲弹夜日][^\n]{0,45}$',
      multiLine: true,
    ),
    RegExp(
      r'^[ \t　]*(?:正文|VIP)?[ \t]*第[ \t]*[0-9]{1,5}[ \t]*[章节回话幕][^\n]{0,40}$',
      multiLine: true,
    ),
    // 日轻常见独立章节名：序章/终章/间章/幕间/后记/番外/特典/人物介绍等
    RegExp(
      r'^[ \t　]*[◆◇★☆●○■□【\[（(]?[ \t]*(?:序章|序幕|楔子|引子|终章|尾声|后记|後記|间章|間章|幕间|幕間|番外篇?|外传|外傳|特典|短篇|人物介绍|登场人物|登場人物|作品简介|内容简介)(?:[ \t　:：·\-—\.．\)）】\]][^\n]{0,40}|[ \t]*)$',
      multiLine: true,
    ),
    // 英文轻小说/网文章节标记：Chapter / Prologue / Epilogue / Interlude / Vol. / Episode / Stage / Act
    RegExp(
      r'^[ \t　]*[◆◇★☆●○■□【\[]?[ \t]*(?:Chapter|Episode|Stage|Act|Volume|Vol\.?|Part|Section)[ \t]+\d+[^\n]{0,50}$',
      caseSensitive: false,
      multiLine: true,
    ),
    RegExp(
      r'^[ \t　]*[◆◇★☆●○■□【\[]?[ \t]*(?:Prologue|Epilogue|Interlude|Afterword)(?:[ \t\.\-—:：][^\n]{0,50}|[ \t]*)$',
      caseSensitive: false,
      multiLine: true,
    ),
  ];

  /// 低于该长度的连续命中块视为目录页；孤立短章会合并到相邻章节，避免静默丢字。
  static const int minChapterChars = 200;

  /// 连续至少多少个短命中才判定为目录页。
  static const int tocRunThreshold = 3;

  /// 章节标题最大长度，超过视为误匹配的正文行。
  static const int maxTitleChars = 60;

  /// 降级定长切分的块大小。
  static const int defaultChunkChars = 5000;

  static SplitResult split(String text, {int chunkChars = defaultChunkChars}) {
    if (text.trim().isEmpty) {
      return const SplitResult(
        chapters: <ChapterDraft>[],
        fallbackUsed: true,
        note: '空文本',
      );
    }

    final hits = <_Hit>[];
    for (final pattern in _titlePatterns) {
      for (final match in pattern.allMatches(text)) {
        final raw = text.substring(match.start, match.end);
        final title = raw.replaceFirst(_leadingTrim, '').trim();
        if (title.isEmpty || title.length > maxTitleChars) continue;
        hits.add(_Hit(match.start, title));
      }
    }

    hits.sort((a, b) => a.pos.compareTo(b.pos));

    // 去重：同一位置只保留一个（多个模式可能命中同一行）
    final uniqueHits = <_Hit>[];
    for (final h in hits) {
      if (uniqueHits.isNotEmpty && (h.pos - uniqueHits.last.pos).abs() < 2) {
        continue;
      }
      uniqueHits.add(h);
    }

    if (uniqueHits.length >= 2) {
      final rawChapters = <ChapterDraft>[];
      // 第一章之前的内容（楔子/序章）单独成章（或并入第一章）
      if (uniqueHits.first.pos > 0 &&
          text.substring(0, uniqueHits.first.pos).trim().isNotEmpty) {
        rawChapters.add(ChapterDraft(
          title: '序章',
          charStart: 0,
          charEnd: uniqueHits.first.pos,
        ));
      }
      for (var i = 0; i < uniqueHits.length; i++) {
        final start = uniqueHits[i].pos;
        final end =
            i + 1 < uniqueHits.length ? uniqueHits[i + 1].pos : text.length;
        if (end - start < 1) continue;
        rawChapters.add(ChapterDraft(
          title: uniqueHits[i].title,
          charStart: start,
          charEnd: end,
        ));
      }

      final merged = _collapseShortChapters(rawChapters);
      if (merged.length >= 2) {
        return SplitResult(
          chapters: merged,
          fallbackUsed: false,
          note: '识别到 ${merged.length} 章',
        );
      }
    }

    // 降级：定长切分，保证任何文件都能读
    final fallback = <ChapterDraft>[];
    var start = 0;
    var idx = 1;
    while (start < text.length) {
      final end = (start + chunkChars) > text.length
          ? text.length
          : start + chunkChars;
      fallback.add(ChapterDraft(
        title: '第 $idx 节',
        charStart: start,
        charEnd: end,
      ));
      start = end;
      idx++;
    }
    return SplitResult(
      chapters: fallback,
      fallbackUsed: true,
      note: '未识别到章节标题，已按 $chunkChars 字定长切分（${fallback.length} 段）',
    );
  }

  /// 连续 ≥ [tocRunThreshold] 段超短命中视为目录页跳过；
  /// 孤立超短章（如短番外/尾声/卷标）合并到相邻章节，避免静默丢失正文。
  static List<ChapterDraft> _collapseShortChapters(List<ChapterDraft> input) {
    final result = <ChapterDraft>[];
    int? pendingStart;
    var i = 0;
    while (i < input.length) {
      final cur = input[i];
      if (cur.charLength >= minChapterChars) {
        final start = pendingStart ?? cur.charStart;
        pendingStart = null;
        result.add(ChapterDraft(
          title: cur.title,
          charStart: start,
          charEnd: cur.charEnd,
        ));
        i++;
        continue;
      }

      // 统计连续短段长度
      var runEnd = i;
      while (runEnd < input.length &&
          input[runEnd].charLength < minChapterChars &&
          input[runEnd].title != '序章') {
        runEnd++;
      }
      final runLen = runEnd - i;
      if (runLen >= tocRunThreshold) {
        // 连续目录行：跳过目录块
        i = runEnd;
        continue;
      }

      // 孤立短段：卷标题应并入下一章开头，其它短段合并到上一章（若尚无上一章则延后并入下一章）
      if (_volumeHeader.hasMatch(cur.title)) {
        pendingStart ??= cur.charStart;
      } else if (result.isNotEmpty) {
        final prev = result.removeLast();
        result.add(ChapterDraft(
          title: prev.title,
          charStart: prev.charStart,
          charEnd: cur.charEnd,
        ));
      } else {
        pendingStart ??= cur.charStart;
      }
      i++;
    }

    if (pendingStart != null && input.isNotEmpty) {
      result.add(ChapterDraft(
        title: input.first.title,
        charStart: pendingStart,
        charEnd: input.last.charEnd,
      ));
    }
    return result;
  }
}

class _Hit {
  const _Hit(this.pos, this.title);

  final int pos;
  final String title;
}
