import 'package:material_ui/material_ui.dart';

import '../../core/reader/text_formatter.dart';

/// 参照静读天下（Moon+ Reader）的中文逐行两端对齐渲染器。
///
/// 为什么不能直接用 Flutter 自带的 `TextAlign.justify`：
/// SkParagraph 的两端对齐只拉伸 ASCII 空格，中文段落字间无空格导致完全失效，
/// 右侧常残留 15~35px 参差空白，在手机屏幕上呈现明显的「整体偏左」观感。
///
/// 本组件利用 `TextPainter.computeLineMetrics()` 复用系统断行规则（保留标点避头尾），
/// 再把每个**非段落末行**右侧的剩余空白均匀分配到该行字间距中，
/// 实现左右边缘严格齐平的纸质书排印效果，并统一渲染段间距 [paragraphSpacing]。
class CjkJustifiedText extends StatelessWidget {
  const CjkJustifiedText({
    super.key,
    required this.text,
    required this.style,
    required this.textScaler,
    this.paragraphSpacing = 10.0,
    this.justifyLastLine = false,
  });

  final String text;
  final TextStyle style;
  final TextScaler textScaler;
  final double paragraphSpacing;

  /// 当本段被分页截断、正文延续到下一页时为 true，使当前页最后一行也做两端对齐。
  final bool justifyLastLine;

  /// 与渲染完全一致的 `TextSpan` 构造器，供 [TextPainterPager] 测量分页高度。
  static TextSpan buildMeasureSpan(
    String text, {
    required TextStyle style,
    required double paragraphSpacing,
  }) {
    if (text.isEmpty || paragraphSpacing <= 0) {
      return TextSpan(text: text, style: style);
    }
    final paragraphs = text.split('\n');
    if (paragraphs.length <= 1) {
      return TextSpan(text: text, style: style);
    }
    final spacerStyle = TextStyle(
      fontSize: paragraphSpacing,
      height: 1.0,
    );
    final children = <InlineSpan>[];
    for (var i = 0; i < paragraphs.length; i++) {
      if (i > 0) {
        children.add(TextSpan(text: '\n\n', style: spacerStyle));
      }
      if (paragraphs[i].isNotEmpty) {
        children.add(TextSpan(text: paragraphs[i], style: style));
      }
    }
    return TextSpan(style: style, children: children);
  }

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        if (!maxWidth.isFinite || maxWidth <= 1) {
          return Text(text, style: style, textScaler: textScaler);
        }
        final paragraphs = text.split('\n');
        final laidOut = _layoutAll(
          paragraphs: paragraphs,
          maxWidth: maxWidth,
          style: style,
          textScaler: textScaler,
          paragraphSpacing: paragraphSpacing,
          justifyLastLine: justifyLastLine,
        );
        return Semantics(
          label: text,
          child: CustomPaint(
            size: Size(maxWidth, laidOut.totalHeight),
            painter: _JustifiedLinesPainter(
              lines: laidOut.lines,
              baseStyle: style,
              textScaler: textScaler,
              maxWidth: maxWidth,
            ),
          ),
        );
      },
    );
  }
}

class _LaidOutLine {
  const _LaidOutLine({
    required this.text,
    required this.y,
    required this.extraLetterSpacing,
    required this.centered,
  });

  final String text;
  final double y;
  final double extraLetterSpacing;
  final bool centered;
}

class _LaidOutBlock {
  const _LaidOutBlock(this.lines, this.totalHeight);

  final List<_LaidOutLine> lines;
  final double totalHeight;
}

_LaidOutBlock _layoutAll({
  required List<String> paragraphs,
  required double maxWidth,
  required TextStyle style,
  required TextScaler textScaler,
  required double paragraphSpacing,
  required bool justifyLastLine,
}) {
  final out = <_LaidOutLine>[];
  final baseLetterSpacing = style.letterSpacing ?? 0.0;
  final fontSize = style.fontSize ?? 18.0;
  final maxExtra = fontSize * 0.45;
  final tp = TextPainter(
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  );
  var y = 0.0;
  var renderedAny = false;

  try {
    for (var pIdx = 0; pIdx < paragraphs.length; pIdx++) {
      final para = paragraphs[pIdx];
      if (para.isEmpty) continue;
      if (renderedAny && paragraphSpacing > 0) {
        y += paragraphSpacing;
      }
      renderedAny = true;

      if (TextFormatter.isDividerLine(para)) {
        tp.text = TextSpan(text: para.trim(), style: style);
        tp.layout(maxWidth: maxWidth);
        out.add(_LaidOutLine(
          text: para.trim(),
          y: y,
          extraLetterSpacing: 0,
          centered: true,
        ));
        y += tp.height;
        continue;
      }

      tp.text = TextSpan(text: para, style: style);
      tp.layout(maxWidth: maxWidth);
      final metrics = tp.computeLineMetrics();
      if (metrics.isEmpty) {
        y += tp.height;
        continue;
      }

      final isLastParagraph = pIdx == paragraphs.length - 1;
      var cursor = 0;
      for (var i = 0; i < metrics.length; i++) {
        final m = metrics[i];
        final range = tp.getLineBoundary(TextPosition(offset: cursor));
        var start = range.start;
        var end = range.end;
        if (start < cursor) start = cursor;
        if (end < start) end = start;
        if (end > para.length) end = para.length;
        // 防止极端情况下 getLineBoundary 未推进导致死循环
        if (end == start && start < para.length) {
          end = para.length;
        }
        final lineText = para.substring(start, end).trimRight();
        cursor = end;
        while (cursor < para.length && para.codeUnitAt(cursor) == 0x20) {
          cursor++;
        }

        final isLastLineOfPara = i == metrics.length - 1;
        final shouldJustify =
            !isLastLineOfPara || (isLastParagraph && justifyLastLine);
        var extra = 0.0;
        if (shouldJustify && lineText.isNotEmpty) {
          final glyphCount = lineText.runes.length;
          final slack = maxWidth - m.width;
          if (glyphCount >= 2 && slack > 0.5) {
            extra = (slack / (glyphCount - 1)).clamp(0.0, maxExtra);
          }
        }

        out.add(_LaidOutLine(
          text: lineText,
          y: y + (m.baseline - m.ascent),
          extraLetterSpacing: baseLetterSpacing + extra,
          centered: false,
        ));
      }
      y += tp.height;
    }
  } finally {
    tp.dispose();
  }

  return _LaidOutBlock(out, y);
}

class _JustifiedLinesPainter extends CustomPainter {
  const _JustifiedLinesPainter({
    required this.lines,
    required this.baseStyle,
    required this.textScaler,
    required this.maxWidth,
  });

  final List<_LaidOutLine> lines;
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
    try {
      for (final line in lines) {
        if (line.text.isEmpty) continue;
        tp.text = TextSpan(
          text: line.text,
          style: baseStyle.copyWith(letterSpacing: line.extraLetterSpacing),
        );
        tp.layout(maxWidth: maxWidth + 4);
        final dx = line.centered
            ? ((maxWidth - tp.width) / 2).clamp(0.0, maxWidth)
            : 0.0;
        tp.paint(canvas, Offset(dx, line.y));
      }
    } finally {
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _JustifiedLinesPainter oldDelegate) =>
      oldDelegate.lines != lines ||
      oldDelegate.baseStyle != baseStyle ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.maxWidth != maxWidth;
}
