import 'package:material_ui/material_ui.dart';

import '../../core/reader/text_formatter.dart';

/// 静读天下（Moon+ Reader）风格的中文书精确排版引擎。
///
/// 核心特性：
/// 1. **像素级精确 2em 段首缩进**：实测当前字体单汉字宽度 `emWidth`，段首固定从
///    `dx = 2 * emWidth` 起排，绝不依赖宽度不稳定的全角空格 `\u3000\u3000`，
///    所有段落首字严格垂直对齐。
/// 2. **中文标点避头尾与标点挤压**：`，。、！？；：）》】」』”’…` 不落行首，
///    `（《【「『“‘` 不落行尾；英文单词与连续数字保持完整不拆散。
/// 3. **逐词精确坐标两端对齐**：非末行将剩余宽度均匀分配到词间坐标，
///    末字右边缘严格贴齐版心右边界，无尾随 `letterSpacing` 溢出，视觉绝对居中。
class CnBookTypesetter {
  CnBookTypesetter._();

  /// 行首禁止出现的标点（避头点）。
  static const String _noLineStart = '，。、！？；：）》】」』”’…—·.,!?;:)]}';

  /// 行尾禁止出现的标点（避尾点）。
  static const String _noLineEnd = '（《【「『“‘([';

  /// 将一段中文正文切分为排版 Token：连续 ASCII 字母/数字保留为整词，其余按字/标点切分。
  static List<String> tokenize(String paragraph) {
    final tokens = <String>[];
    final runes = paragraph.runes.toList(growable: false);
    var i = 0;
    while (i < runes.length) {
      final r = runes[i];
      if (_isAsciiWord(r)) {
        final start = i;
        while (i < runes.length && _isAsciiWord(runes[i])) {
          i++;
        }
        tokens.add(String.fromCharCodes(runes.sublist(start, i)));
        continue;
      }
      if (r == 0x20 || r == 0x09) {
        // 连续空白压缩为单个空格
        while (i < runes.length && (runes[i] == 0x20 || runes[i] == 0x09)) {
          i++;
        }
        if (tokens.isNotEmpty) tokens.add(' ');
        continue;
      }
      tokens.add(String.fromCharCode(r));
      i++;
    }
    return tokens;
  }

  static bool _isAsciiWord(int rune) =>
      (rune >= 0x30 && rune <= 0x39) || // 0-9
      (rune >= 0x41 && rune <= 0x5A) || // A-Z
      (rune >= 0x61 && rune <= 0x7A) || // a-z
      rune == 0x5F || // _
      rune == 0x27; // '

  static bool _isNoStart(String token) =>
      token.length == 1 && _noLineStart.contains(token);

  static bool _isNoEnd(String token) =>
      token.length == 1 && _noLineEnd.contains(token);

  /// 计算整段或多段文本的精确行布局（供分页高度测量与绘制共用，保证 100% 一致）。
  static CnBookLayout layout({
    required String text,
    required TextStyle style,
    required double maxWidth,
    required TextScaler textScaler,
    required double paragraphSpacing,
    required bool firstLineIndent,
    String? chapterTitle,
    bool indentFirstParagraph = true,
    bool justifyLastLine = false,
  }) {
    if (text.isEmpty || maxWidth <= 1) {
      return const CnBookLayout(lines: <CnBookLine>[], totalHeight: 0);
    }

    // 剥离基础字距，由逐词坐标统一控制，避免尾随 letterSpacing 造成右缘偏移。
    final baseGap = style.letterSpacing ?? 0.0;
    final tokenStyle = style.copyWith(letterSpacing: 0.0);
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    );
    final widthCache = <String, double>{};

    double measureToken(String token) {
      final hit = widthCache[token];
      if (hit != null) return hit;
      tp.text = TextSpan(text: token, style: tokenStyle);
      tp.layout();
      final w = tp.width;
      widthCache[token] = w;
      return w;
    }

    final lines = <CnBookLine>[];
    var y = 0.0;

    try {
      tp.text = TextSpan(text: '国', style: tokenStyle);
      tp.layout();
      final emWidth = tp.width > 0 ? tp.width : (style.fontSize ?? 18.0);
      final lineHeightPx =
          tp.height > 0 ? tp.height : (style.fontSize ?? 18.0) * (style.height ?? 1.7);
      final indentPx = firstLineIndent ? (emWidth * 2 + baseGap * 2) : 0.0;
      final maxExtraGap = emWidth * 0.55;
      final titleNorm = chapterTitle?.trim();

      final paragraphs = text.split('\n');
      var renderedAny = false;

      for (var pIdx = 0; pIdx < paragraphs.length; pIdx++) {
        final rawPara = paragraphs[pIdx];
        final para = rawPara.replaceFirst(RegExp(r'^[ \t\u3000]+'), '').trimRight();
        if (para.isEmpty) continue;

        if (renderedAny && paragraphSpacing > 0) {
          y += paragraphSpacing;
        }
        final isFirstParagraph = !renderedAny;
        renderedAny = true;

        // 1) 场景分隔线：居中绘制，不缩进不拉伸
        if (TextFormatter.isDividerLine(para)) {
          final w = measureToken(para);
          lines.add(CnBookLine(
            tokens: [para],
            tokenWidths: [w],
            startX: ((maxWidth - w) / 2).clamp(0.0, maxWidth),
            y: y,
            gap: 0,
            isTitle: false,
          ));
          y += lineHeightPx;
          continue;
        }

        // 2) 章节首行标题：不缩进，自然左对齐并加粗
        final isTitleLine = isFirstParagraph &&
            titleNorm != null &&
            titleNorm.isNotEmpty &&
            para == titleNorm;
        if (isTitleLine) {
          final titleStyle = tokenStyle.copyWith(fontWeight: FontWeight.w600);
          tp.text = TextSpan(text: para, style: titleStyle);
          tp.layout(maxWidth: maxWidth);
          lines.add(CnBookLine(
            tokens: [para],
            tokenWidths: [tp.width],
            startX: 0,
            y: y,
            gap: 0,
            isTitle: true,
          ));
          y += tp.height;
          continue;
        }

        // 3) 普通中文段落：逐词贪心断行 + 避头尾 + 精确 2em 首行缩进 + 两端对齐
        final tokens = tokenize(para);
        if (tokens.isEmpty) continue;
        final tokenWidths = [for (final t in tokens) measureToken(t)];

        final shouldIndentThisPara =
            firstLineIndent && (!isFirstParagraph || indentFirstParagraph);
        final paraLines = <({List<String> t, List<double> w, double startX})>[];

        var idx = 0;
        var lineNo = 0;
        while (idx < tokens.length) {
          // 跳过行首多余 ASCII 空格
          while (idx < tokens.length && tokens[idx] == ' ') {
            idx++;
          }
          if (idx >= tokens.length) break;

          final startX = (lineNo == 0 && shouldIndentThisPara) ? indentPx : 0.0;
          final avail = (maxWidth - startX).clamp(emWidth, maxWidth);

          final lt = <String>[];
          final lw = <double>[];
          var used = 0.0;

          while (idx < tokens.length) {
            final t = tokens[idx];
            final w = tokenWidths[idx];
            final addW = lt.isEmpty ? w : (baseGap + w);
            if (lt.isNotEmpty && used + addW > avail) {
              // 避头点挤压：若下一个是行首禁则标点且轻微超宽（≤ 0.35em），收入本行
              if (_isNoStart(t) && used + addW <= avail + emWidth * 0.35) {
                lt.add(t);
                lw.add(w);
                used += addW;
                idx++;
                break;
              }
              // 避头点回退：否则把本行最后一个普通字拉到下一行与标点同行
              if (_isNoStart(t) && lt.length > 2) {
                lt.removeLast();
                lw.removeLast();
                idx--;
              }
              break;
            }
            lt.add(t);
            lw.add(w);
            used += addW;
            idx++;
          }

          // 避尾点回退：若本行以开引号/左括号结尾且后面还有内容，将其移至下一行开头
          if (idx < tokens.length && lt.length > 1 && _isNoEnd(lt.last)) {
            lt.removeLast();
            lw.removeLast();
            idx--;
          }

          // 去掉行尾多余空格
          while (lt.length > 1 && lt.last == ' ') {
            lt.removeLast();
            lw.removeLast();
          }

          paraLines.add((t: lt, w: lw, startX: startX));
          lineNo++;
        }

        final isLastParagraph = pIdx == paragraphs.length - 1;
        for (var i = 0; i < paraLines.length; i++) {
          final pl = paraLines[i];
          final isLastLineOfPara = i == paraLines.length - 1;
          final justify =
              !isLastLineOfPara || (isLastParagraph && justifyLastLine);
          var gap = baseGap;
          if (justify && pl.t.length >= 2) {
            var sumW = 0.0;
            for (final w in pl.w) {
              sumW += w;
            }
            final targetW = maxWidth - pl.startX;
            final slack = targetW - sumW;
            if (slack > 0) {
              gap = (slack / (pl.t.length - 1)).clamp(0.0, baseGap + maxExtraGap);
            } else {
              // 标点挤压略超宽时，微幅收缩字距使末字严格贴齐右缘
              gap = (slack / (pl.t.length - 1)).clamp(-emWidth * 0.12, baseGap);
            }
          }
          lines.add(CnBookLine(
            tokens: pl.t,
            tokenWidths: pl.w,
            startX: pl.startX,
            y: y,
            gap: gap,
            isTitle: false,
          ));
          y += lineHeightPx;
        }
      }
    } finally {
      tp.dispose();
    }

    return CnBookLayout(lines: lines, totalHeight: y);
  }
}

class CnBookLine {
  const CnBookLine({
    required this.tokens,
    required this.tokenWidths,
    required this.startX,
    required this.y,
    required this.gap,
    required this.isTitle,
  });

  final List<String> tokens;
  final List<double> tokenWidths;
  final double startX;
  final double y;
  final double gap;
  final bool isTitle;
}

class CnBookLayout {
  const CnBookLayout({
    required this.lines,
    required this.totalHeight,
  });

  final List<CnBookLine> lines;
  final double totalHeight;
}

/// 静读天下（中文书版）精确排版视图组件。
class CnBookJustifiedText extends StatelessWidget {
  const CnBookJustifiedText({
    super.key,
    required this.text,
    required this.style,
    required this.textScaler,
    this.paragraphSpacing = 10.0,
    this.firstLineIndent = true,
    this.chapterTitle,
    this.indentFirstParagraph = true,
    this.justifyLastLine = false,
  });

  final String text;
  final TextStyle style;
  final TextScaler textScaler;
  final double paragraphSpacing;
  final bool firstLineIndent;
  final String? chapterTitle;
  final bool indentFirstParagraph;
  final bool justifyLastLine;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        if (!maxWidth.isFinite || maxWidth <= 1) {
          return Text(text, style: style, textScaler: textScaler);
        }
        final layout = CnBookTypesetter.layout(
          text: text,
          style: style,
          maxWidth: maxWidth,
          textScaler: textScaler,
          paragraphSpacing: paragraphSpacing,
          firstLineIndent: firstLineIndent,
          chapterTitle: chapterTitle,
          indentFirstParagraph: indentFirstParagraph,
          justifyLastLine: justifyLastLine,
        );
        return Semantics(
          label: text,
          child: CustomPaint(
            size: Size(maxWidth, layout.totalHeight),
            painter: _CnBookPainter(
              lines: layout.lines,
              baseStyle: style.copyWith(letterSpacing: 0.0),
              textScaler: textScaler,
              maxWidth: maxWidth,
            ),
          ),
        );
      },
    );
  }
}

class _CnBookPainter extends CustomPainter {
  const _CnBookPainter({
    required this.lines,
    required this.baseStyle,
    required this.textScaler,
    required this.maxWidth,
  });

  final List<CnBookLine> lines;
  final TextStyle baseStyle;
  final TextScaler textScaler;
  final double maxWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    );
    final titleStyle = baseStyle.copyWith(fontWeight: FontWeight.w600);
    try {
      for (final line in lines) {
        if (line.isTitle && line.tokens.isNotEmpty) {
          tp.text = TextSpan(text: line.tokens.first, style: titleStyle);
          tp.layout(maxWidth: maxWidth);
          tp.paint(canvas, Offset(line.startX, line.y));
          continue;
        }
        var x = line.startX;
        for (var i = 0; i < line.tokens.length; i++) {
          final token = line.tokens[i];
          if (token != ' ') {
            tp.text = TextSpan(text: token, style: baseStyle);
            tp.layout();
            tp.paint(canvas, Offset(x, line.y));
          }
          x += line.tokenWidths[i] + line.gap;
        }
      }
    } finally {
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _CnBookPainter oldDelegate) =>
      oldDelegate.lines != lines ||
      oldDelegate.baseStyle != baseStyle ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.maxWidth != maxWidth;
}
