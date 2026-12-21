import 'package:material_ui/material_ui.dart';

import '../../core/reader/reader_settings.dart';

/// 阅读主题配色（宣纸浅色 / 护眼米黄 / 夜间暖炭）。
/// 颜色只在 UI 层，不参与分页测量。
class ReaderPalette {
  const ReaderPalette({
    required this.background,
    required this.foreground,
    required this.secondary,
    required this.divider,
    required this.accent,
  });

  final Color background;
  final Color foreground;
  final Color secondary;
  final Color divider;
  final Color accent;

  /// 极简纸质书（宣纸微暖白）
  static const ReaderPalette light = ReaderPalette(
    background: Color(0xFFF8F5EF),
    foreground: Color(0xFF24211D),
    secondary: Color(0xFF7B7266),
    divider: Color(0xFFE5DDD0),
    accent: Color(0xFF6E4E37),
  );

  /// 护眼模式（温润低蓝光羊皮纸）
  static const ReaderPalette sepia = ReaderPalette(
    background: Color(0xFFEFE5CE),
    foreground: Color(0xFF342A1C),
    secondary: Color(0xFF7A6A52),
    divider: Color(0xFFD9CCB0),
    accent: Color(0xFF5C6B4E),
  );

  /// 夜间深色（暖炭墨黑，降低高对比眩光）
  static const ReaderPalette dark = ReaderPalette(
    background: Color(0xFF161614),
    foreground: Color(0xFFDDD7CC),
    secondary: Color(0xFF8E877C),
    divider: Color(0xFF2F2D28),
    accent: Color(0xFFC39E79),
  );

  static ReaderPalette of(ReaderTheme theme) => switch (theme) {
        ReaderTheme.light => light,
        ReaderTheme.dark => dark,
        ReaderTheme.sepia => sepia,
      };

  static String label(ReaderTheme theme) => switch (theme) {
        ReaderTheme.light => '浅色',
        ReaderTheme.dark => '深色',
        ReaderTheme.sepia => '护眼',
      };
}
