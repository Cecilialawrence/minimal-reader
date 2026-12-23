/// 阅读主题。
enum ReaderTheme { light, dark, sepia }

/// 翻页方式。
enum ReaderMode {
  /// 左右分页：点按左右两侧或左右滑动翻页。
  paged,

  /// 上下滚动：连续长页，符合静读天下式无缝滚动习惯。
  scroll,
}

/// 阅读排版风格。
enum ReaderLayoutStyle {
  /// 中文书版（静读天下风格）：精确 2em 像素段首缩进、标点避头尾、逐字精确两端对齐。
  cnBook,

  /// 日轻清朗版：保留轻小说对话与场景节奏的宽松版式。
  lightNovel,
}

/// 阅读字体风格。
enum ReaderFont {
  /// 系统默认无衬线（黑体 / MiSans）
  system,

  /// 经典衬线宋体（纸质书排印感）
  serif,

  /// 轻盈细黑（柔和不刺眼）
  light,

  /// 优雅楷体（若系统未内置楷体则优雅回落宋体）
  kai,
}

/// 阅读设置：纯数据 + 字符串序列化，可脱离 Flutter 单元测试。
///
/// 容错是硬要求：设置读坏了、值越界了，都必须回落到默认值——
/// 一串坏数据不该让一本书变成打不开。
class ReaderSettings {
  const ReaderSettings({
    this.fontSize = defaultFontSize,
    this.lineHeight = defaultLineHeight,
    this.letterSpacing = defaultLetterSpacing,
    this.paragraphSpacing = defaultParagraphSpacing,
    this.horizontalMargin = defaultHorizontalMargin,
    this.theme = ReaderTheme.light,
    this.mode = ReaderMode.paged,
    this.font = ReaderFont.serif,
    this.layoutStyle = ReaderLayoutStyle.cnBook,
    this.firstLineIndent = true,
  });

  static const double defaultFontSize = 18;
  static const double defaultLineHeight = 1.7;
  static const double defaultLetterSpacing = 0.4;
  static const double defaultParagraphSpacing = 10;
  static const double defaultHorizontalMargin = 20;
  static const double minFontSize = 14;
  static const double maxFontSize = 30;
  static const double fontSizeStep = 2;
  static const double minLineHeight = 1.2;
  static const double maxLineHeight = 2.4;
  static const double lineHeightStep = 0.1;
  static const double minLetterSpacing = 0.0;
  static const double maxLetterSpacing = 2.0;
  static const double letterSpacingStep = 0.2;
  static const double minParagraphSpacing = 0;
  static const double maxParagraphSpacing = 24;
  static const double paragraphSpacingStep = 2;
  static const double minHorizontalMargin = 12;
  static const double maxHorizontalMargin = 36;
  static const double horizontalMarginStep = 4;

  static const String keyFontSize = 'reader.fontSize';
  static const String keyLineHeight = 'reader.lineHeight';
  static const String keyLetterSpacing = 'reader.letterSpacing';
  static const String keyParagraphSpacing = 'reader.paragraphSpacing';
  static const String keyHorizontalMargin = 'reader.horizontalMargin';
  static const String keyTheme = 'reader.theme';
  static const String keyMode = 'reader.mode';
  static const String keyFont = 'reader.font';
  static const String keyLayoutStyle = 'reader.layoutStyle';
  static const String keyFirstLineIndent = 'reader.firstLineIndent';

  final double fontSize;
  final double lineHeight;
  final double letterSpacing;
  final double paragraphSpacing;
  final double horizontalMargin;
  final ReaderTheme theme;
  final ReaderMode mode;
  final ReaderFont font;
  final ReaderLayoutStyle layoutStyle;
  final bool firstLineIndent;

  ReaderSettings copyWith({
    double? fontSize,
    double? lineHeight,
    double? letterSpacing,
    double? paragraphSpacing,
    double? horizontalMargin,
    ReaderTheme? theme,
    ReaderMode? mode,
    ReaderFont? font,
    ReaderLayoutStyle? layoutStyle,
    bool? firstLineIndent,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      theme: theme ?? this.theme,
      mode: mode ?? this.mode,
      font: font ?? this.font,
      layoutStyle: layoutStyle ?? this.layoutStyle,
      firstLineIndent: firstLineIndent ?? this.firstLineIndent,
    );
  }

  bool get canIncreaseFont => fontSize < maxFontSize;
  bool get canDecreaseFont => fontSize > minFontSize;
  bool get canIncreaseLine => lineHeight < maxLineHeight;
  bool get canDecreaseLine => lineHeight > minLineHeight;
  bool get canIncreaseLetterSpacing => letterSpacing < maxLetterSpacing;
  bool get canDecreaseLetterSpacing => letterSpacing > minLetterSpacing;
  bool get canIncreaseParagraphSpacing =>
      paragraphSpacing < maxParagraphSpacing;
  bool get canDecreaseParagraphSpacing =>
      paragraphSpacing > minParagraphSpacing;
  bool get canIncreaseHorizontalMargin =>
      horizontalMargin < maxHorizontalMargin;
  bool get canDecreaseHorizontalMargin =>
      horizontalMargin > minHorizontalMargin;

  ReaderSettings increasedFont() => copyWith(
        fontSize: _clampRound(fontSize + fontSizeStep, minFontSize, maxFontSize),
      );

  ReaderSettings decreasedFont() => copyWith(
        fontSize: _clampRound(fontSize - fontSizeStep, minFontSize, maxFontSize),
      );

  ReaderSettings increasedLine() => copyWith(
        lineHeight:
            _clampRound(lineHeight + lineHeightStep, minLineHeight, maxLineHeight),
      );

  ReaderSettings decreasedLine() => copyWith(
        lineHeight:
            _clampRound(lineHeight - lineHeightStep, minLineHeight, maxLineHeight),
      );

  ReaderSettings increasedLetterSpacing() => copyWith(
        letterSpacing: _clampRound(
          letterSpacing + letterSpacingStep,
          minLetterSpacing,
          maxLetterSpacing,
        ),
      );

  ReaderSettings decreasedLetterSpacing() => copyWith(
        letterSpacing: _clampRound(
          letterSpacing - letterSpacingStep,
          minLetterSpacing,
          maxLetterSpacing,
        ),
      );

  ReaderSettings increasedParagraphSpacing() => copyWith(
        paragraphSpacing: _clampRound(
          paragraphSpacing + paragraphSpacingStep,
          minParagraphSpacing,
          maxParagraphSpacing,
        ),
      );

  ReaderSettings decreasedParagraphSpacing() => copyWith(
        paragraphSpacing: _clampRound(
          paragraphSpacing - paragraphSpacingStep,
          minParagraphSpacing,
          maxParagraphSpacing,
        ),
      );

  ReaderSettings increasedHorizontalMargin() => copyWith(
        horizontalMargin: _clampRound(
          horizontalMargin + horizontalMarginStep,
          minHorizontalMargin,
          maxHorizontalMargin,
        ),
      );

  ReaderSettings decreasedHorizontalMargin() => copyWith(
        horizontalMargin: _clampRound(
          horizontalMargin - horizontalMarginStep,
          minHorizontalMargin,
          maxHorizontalMargin,
        ),
      );

  Map<String, String> toMap() => {
        keyFontSize: fontSize.toString(),
        keyLineHeight: lineHeight.toString(),
        keyLetterSpacing: letterSpacing.toString(),
        keyParagraphSpacing: paragraphSpacing.toString(),
        keyHorizontalMargin: horizontalMargin.toString(),
        keyTheme: theme.name,
        keyMode: mode.name,
        keyFont: font.name,
        keyLayoutStyle: layoutStyle.name,
        keyFirstLineIndent: firstLineIndent ? '1' : '0',
      };

  /// 从 Settings 表的键值解析；任何异常输入都回落默认值。
  static ReaderSettings fromMap(Map<String, String> map) {
    final size = double.tryParse(map[keyFontSize] ?? '');
    final line = double.tryParse(map[keyLineHeight] ?? '');
    final spacing = double.tryParse(map[keyLetterSpacing] ?? '');
    final paraSpacing = double.tryParse(map[keyParagraphSpacing] ?? '');
    final margin = double.tryParse(map[keyHorizontalMargin] ?? '');
    final themeName = map[keyTheme];
    final modeName = map[keyMode];
    final fontName = map[keyFont];
    final layoutName = map[keyLayoutStyle];
    final indentRaw = map[keyFirstLineIndent];
    return ReaderSettings(
      fontSize: _clampRound(size ?? defaultFontSize, minFontSize, maxFontSize),
      lineHeight:
          _clampRound(line ?? defaultLineHeight, minLineHeight, maxLineHeight),
      letterSpacing: _clampRound(
        spacing ?? defaultLetterSpacing,
        minLetterSpacing,
        maxLetterSpacing,
      ),
      paragraphSpacing: _clampRound(
        paraSpacing ?? defaultParagraphSpacing,
        minParagraphSpacing,
        maxParagraphSpacing,
      ),
      horizontalMargin: _clampRound(
        margin ?? defaultHorizontalMargin,
        minHorizontalMargin,
        maxHorizontalMargin,
      ),
      theme: ReaderTheme.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => ReaderTheme.light,
      ),
      mode: ReaderMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ReaderMode.paged,
      ),
      font: ReaderFont.values.firstWhere(
        (f) => f.name == fontName,
        orElse: () => ReaderFont.serif,
      ),
      layoutStyle: ReaderLayoutStyle.values.firstWhere(
        (s) => s.name == layoutName,
        orElse: () => ReaderLayoutStyle.cnBook,
      ),
      firstLineIndent: indentRaw == null ? true : indentRaw != '0',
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
      other.letterSpacing == letterSpacing &&
      other.paragraphSpacing == paragraphSpacing &&
      other.horizontalMargin == horizontalMargin &&
      other.theme == theme &&
      other.mode == mode &&
      other.font == font &&
      other.layoutStyle == layoutStyle &&
      other.firstLineIndent == firstLineIndent;

  @override
  int get hashCode => Object.hash(
        fontSize,
        lineHeight,
        letterSpacing,
        paragraphSpacing,
        horizontalMargin,
        theme,
        mode,
        font,
        layoutStyle,
        firstLineIndent,
      );

  @override
  String toString() => 'ReaderSettings(fontSize: $fontSize, '
      'lineHeight: $lineHeight, letterSpacing: $letterSpacing, '
      'paragraphSpacing: $paragraphSpacing, margin: $horizontalMargin, '
      'theme: ${theme.name}, mode: ${mode.name}, font: ${font.name}, '
      'layout: ${layoutStyle.name}, indent: $firstLineIndent)';
}