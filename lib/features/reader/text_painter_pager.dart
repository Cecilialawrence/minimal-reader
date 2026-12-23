import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../../core/reader/paginator.dart';
import '../../core/reader/reader_settings.dart';
import 'cn_book_typesetter.dart';

/// 把 TextPainter 作为「高度测量器」注入 [Paginator]，并带轻量 LRU 页缓存。
///
/// TextPainter 属于 dart:ui，只能在主 isolate 使用。
/// 缓存 key 必须包含全部影响排版的参数（宽/高/字号/行距/字体/缩放/正文长度与首尾指纹）。
class TextPainterPager {
  TextPainterPager._();

  static const int _maxCacheEntries = 24;
  static final LinkedHashMap<String, List<PageSlot>> _cache =
      LinkedHashMap<String, List<PageSlot>>();

  static List<PageSlot> paginate({
    required String text,
    required TextStyle style,
    required double maxWidth,
    required double maxHeight,
    required TextScaler textScaler,
    double paragraphSpacing = 10.0,
    ReaderLayoutStyle layoutStyle = ReaderLayoutStyle.cnBook,
    bool firstLineIndent = true,
    String? chapterTitle,
    TextAlign textAlign = TextAlign.justify,
    String? cacheKey,
  }) {
    final key = cacheKey == null
        ? null
        : '$cacheKey|${layoutStyle.name}|$firstLineIndent|'
            '${paragraphSpacing.toStringAsFixed(1)}|${textAlign.name}|'
            '${text.length}|${text.isEmpty ? 0 : text.hashCode}';
    if (key != null) {
      final hit = _cache.remove(key);
      if (hit != null) {
        _cache[key] = hit;
        return hit;
      }
    }

    if (layoutStyle == ReaderLayoutStyle.cnBook) {
      double measureCn(String slice) {
        if (slice.isEmpty) return 0;
        return CnBookTypesetter.layout(
          text: slice,
          style: style,
          maxWidth: maxWidth,
          textScaler: textScaler,
          paragraphSpacing: paragraphSpacing,
          firstLineIndent: firstLineIndent,
          chapterTitle: chapterTitle,
        ).totalHeight;
      }

      final pages =
          Paginator.layout(text, measure: measureCn, maxHeight: maxHeight);
      if (key != null) {
        _cache[key] = pages;
        if (_cache.length > _maxCacheEntries) {
          _cache.remove(_cache.keys.first);
        }
      }
      return pages;
    }

    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      textScaler: textScaler,
    );
    try {
      double measure(String slice) {
        if (slice.isEmpty) return 0;
        if (paragraphSpacing <= 0 || !slice.contains('\n')) {
          painter.text = TextSpan(text: slice, style: style);
          painter.layout(maxWidth: maxWidth);
          return painter.height;
        }
        final paragraphs = slice.split('\n');
        var total = 0.0;
        var rendered = false;
        for (final para in paragraphs) {
          if (para.isEmpty) continue;
          if (rendered) total += paragraphSpacing;
          rendered = true;
          painter.text = TextSpan(text: para, style: style);
          painter.layout(maxWidth: maxWidth);
          total += painter.height;
        }
        return total;
      }

      final pages =
          Paginator.layout(text, measure: measure, maxHeight: maxHeight);
      if (key != null) {
        _cache[key] = pages;
        if (_cache.length > _maxCacheEntries) {
          _cache.remove(_cache.keys.first);
        }
      }
      return pages;
    } finally {
      painter.dispose();
    }
  }

  static void clearCache() => _cache.clear();
}
