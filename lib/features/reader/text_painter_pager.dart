import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../../core/reader/paginator.dart';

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
    TextAlign textAlign = TextAlign.justify,
    String? cacheKey,
  }) {
    final key = cacheKey == null
        ? null
        : '$cacheKey|${textAlign.name}|${text.length}|${text.isEmpty ? 0 : text.hashCode}';
    if (key != null) {
      final hit = _cache.remove(key);
      if (hit != null) {
        _cache[key] = hit;
        return hit;
      }
    }

    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: textAlign,
      textScaler: textScaler,
    );
    try {
      double measure(String slice) {
        painter.text = TextSpan(text: slice, style: style);
        painter.layout(maxWidth: maxWidth);
        return painter.height;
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
