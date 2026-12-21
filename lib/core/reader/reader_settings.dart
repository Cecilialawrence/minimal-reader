/// 阅读主题。
enum ReaderTheme { light, dark, sepia }

/// 翻页方式。
enum ReaderMode {
  /// 左右分页：点按左右两侧或左右滑动翻页。
  paged,

  /// 上下滚动：连续长页，符合网页/漫画式阅读习惯。
  scroll,
}

/// 阅读设置：纯数据 + 字符串序列化，可脱离 Flutter 单元测试。
///
/// 容错是硬要求：设置读坏了、值越界了，都必须回落到默认值——
/// 一串坏数据不该让一本书变成打不开。
class ReaderSettings {
  const ReaderSettings({
    this.fontSize = defaultFontSize,
    this.lineHeight = defaultLineHeight,
    this.theme = ReaderTheme.light,
    this.mode = ReaderMode.paged,
  });

  static const double defaultFontSize = 18;
  static const double defaultLineHeight = 1.7;
  static const double minFontSize = 14;
  static const double maxFontSize = 30;
  static const double fontSizeStep = 2;
  static const double minLineHeight = 1.2;
  static const double maxLineHeight = 2.4;
  static const double lineHeightStep = 0.1;

  static const String keyFontSize = 'reader.fontSize';
  static const String keyLineHeight = 'reader.lineHeight';
  static const String keyTheme = 'reader.theme';
  static const String keyMode = 'reader.mode';

  final double fontSize;
  final double lineHeight;
  final ReaderTheme theme;
  final ReaderMode mode;

  ReaderSettings copyWith({
    double? fontSize,
    double? lineHeight,
    ReaderTheme? theme,
    ReaderMode? mode,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      theme: theme ?? this.theme,
      mode: mode ?? this.mode,
    );
  }

  bool get canIncreaseFont => fontSize < maxFontSize;
  bool get canDecreaseFont => fontSize > minFontSize;
  bool get canIncreaseLine => lineHeight < maxLineHeight;
  bool get canDecreaseLine => lineHeight > minLineHeight;

  ReaderSettings increasedFont() => copyWith(
        fontSize: _clampRound(fontSize + fontSizeStep, minFontSize, maxFontSize),
      );

  ReaderSettings decreasedFont() => copyWith(
        fontSize: _clampRound(fontSize - fontSizeStep, minFontSize, maxFontSize),
      );

  ReaderSettings increasedLine() => copyWith(
        lineHeight: _clampRound(lineHeight + lineHeightStep, minLineHeight, maxLineHeight),
      );

  ReaderSettings decreasedLine() => copyWith(
        lineHeight: _clampRound(lineHeight - lineHeightStep, minLineHeight, maxLineHeight),
      );

  Map<String, String> toMap() => {
        keyFontSize: fontSize.toString(),
        keyLineHeight: lineHeight.toString(),
        keyTheme: theme.name,
        keyMode: mode.name,
      };

  /// 从 Settings 表的键值解析；任何异常输入都回落默认值。
  static ReaderSettings fromMap(Map<String, String> map) {
    final size = double.tryParse(map[keyFontSize] ?? '');
    final line = double.tryParse(map[keyLineHeight] ?? '');
    final themeName = map[keyTheme];
    final modeName = map[keyMode];
    return ReaderSettings(
      fontSize: _clampRound(size ?? defaultFontSize, minFontSize, maxFontSize),
      lineHeight: _clampRound(line ?? defaultLineHeight, minLineHeight, maxLineHeight),
      theme: ReaderTheme.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => ReaderTheme.light,
      ),
      mode: ReaderMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ReaderMode.paged,
      ),
    );
  }

  /// 保留 1 位小数：避免 1.7000000000000002 这类浮点累加噪音导致「设置没变却重排」。
  static double _clampRound(double value, double low, double high) {
    final clamped = value < low ? low : (value > high ? high : value);
    return double.parse(clamped.toStringAsFixed(1));
  }

  @override
  bool operator ==(Object other) =>
      other is ReaderSettings &&
      other.fontSize == fontSize &&
      other.lineHeight == lineHeight &&
      other.theme == theme &&
      other.mode == mode;

  @override
  int get hashCode => Object.hash(fontSize, lineHeight, theme, mode);

  @override
  String toString() => 'ReaderSettings(fontSize: $fontSize, '
      'lineHeight: $lineHeight, theme: ${theme.name}, mode: ${mode.name})';
}