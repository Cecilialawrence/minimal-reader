import 'package:material_ui/material_ui.dart';

import '../../core/parser/encoding_detector.dart';
import '../../core/reader/reader_settings.dart';
import 'reader_palette.dart';

/// 阅读设置面板展示模式：避免底部「字体」与「设置」两个按钮功能完全重复。
enum ReaderSettingsSection {
  /// 排版面板：字号 / 行距 / 主题
  typography,

  /// 完整设置：翻页方式 / 文本编码（F3 手动切换）
  reading,
}

/// 阅读设置面板。改动实时生效，且面板配色随主题即时同步。
Future<void> showReaderSettingsSheet(
  BuildContext context, {
  required ReaderSettings current,
  required ValueChanged<ReaderSettings> onChanged,
  ReaderSettingsSection section = ReaderSettingsSection.typography,
  String? currentEncoding,
  ValueChanged<String>? onEncodingChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      var settings = current;
      var encoding = currentEncoding ?? 'utf-8';
      return StatefulBuilder(
        builder: (builderContext, setSheetState) {
          final palette = ReaderPalette.of(settings.theme);

          void update(ReaderSettings next) {
            if (next == settings) return;
            setSheetState(() => settings = next);
            onChanged(next);
          }

          final labelStyle = TextStyle(fontSize: 13, color: palette.foreground);
          final titleStyle = TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: palette.foreground,
          );

          return Material(
            color: palette.background,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: palette.divider,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        section == ReaderSettingsSection.typography
                            ? '字体与排版'
                            : '阅读设置',
                        style: titleStyle,
                      ),
                      const SizedBox(height: 12),
                      if (section == ReaderSettingsSection.typography) ...[
                        Text('排版风格', style: labelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final layout in ReaderLayoutStyle.values)
                              ChoiceChip(
                                label: Text(readerLayoutLabel(layout)),
                                selected: settings.layoutStyle == layout,
                                onSelected: (_) => update(
                                  settings.copyWith(layoutStyle: layout),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _stepperRow(
                          label: '字号',
                          value: settings.fontSize.toStringAsFixed(0),
                          labelStyle: labelStyle,
                          foreground: palette.foreground,
                          onMinus: settings.canDecreaseFont
                              ? () => update(settings.decreasedFont())
                              : null,
                          onPlus: settings.canIncreaseFont
                              ? () => update(settings.increasedFont())
                              : null,
                        ),
                        _stepperRow(
                          label: '行距',
                          value: settings.lineHeight.toStringAsFixed(1),
                          labelStyle: labelStyle,
                          foreground: palette.foreground,
                          onMinus: settings.canDecreaseLine
                              ? () => update(settings.decreasedLine())
                              : null,
                          onPlus: settings.canIncreaseLine
                              ? () => update(settings.increasedLine())
                              : null,
                        ),
                        _stepperRow(
                          label: '字距',
                          value: settings.letterSpacing.toStringAsFixed(1),
                          labelStyle: labelStyle,
                          foreground: palette.foreground,
                          onMinus: settings.canDecreaseLetterSpacing
                              ? () => update(settings.decreasedLetterSpacing())
                              : null,
                          onPlus: settings.canIncreaseLetterSpacing
                              ? () => update(settings.increasedLetterSpacing())
                              : null,
                        ),
                        _stepperRow(
                          label: '段距',
                          value: settings.paragraphSpacing.toStringAsFixed(0),
                          labelStyle: labelStyle,
                          foreground: palette.foreground,
                          onMinus: settings.canDecreaseParagraphSpacing
                              ? () =>
                                  update(settings.decreasedParagraphSpacing())
                              : null,
                          onPlus: settings.canIncreaseParagraphSpacing
                              ? () =>
                                  update(settings.increasedParagraphSpacing())
                              : null,
                        ),
                        _stepperRow(
                          label: '边距',
                          value: settings.horizontalMargin.toStringAsFixed(0),
                          labelStyle: labelStyle,
                          foreground: palette.foreground,
                          onMinus: settings.canDecreaseHorizontalMargin
                              ? () =>
                                  update(settings.decreasedHorizontalMargin())
                              : null,
                          onPlus: settings.canIncreaseHorizontalMargin
                              ? () =>
                                  update(settings.increasedHorizontalMargin())
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text('段首空两格', style: labelStyle),
                            const Spacer(),
                            Switch(
                              value: settings.firstLineIndent,
                              onChanged: (v) => update(
                                settings.copyWith(firstLineIndent: v),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('字体', style: labelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final font in ReaderFont.values)
                              ChoiceChip(
                                label: Text(
                                  readerFontLabel(font),
                                  style: readerFontPreviewStyle(font),
                                ),
                                selected: settings.font == font,
                                onSelected: (_) =>
                                    update(settings.copyWith(font: font)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('主题', style: labelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final theme in ReaderTheme.values)
                              ChoiceChip(
                                avatar: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: ReaderPalette.of(theme).background,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ReaderPalette.of(theme).secondary,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                label: Text(ReaderPalette.label(theme)),
                                selected: settings.theme == theme,
                                onSelected: (_) =>
                                    update(settings.copyWith(theme: theme)),
                              ),
                          ],
                        ),
                      ] else ...[
                        Text('翻页方式', style: labelStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final mode in ReaderMode.values)
                              ChoiceChip(
                                label: Text(_modeLabel(mode)),
                                selected: settings.mode == mode,
                                onSelected: (_) =>
                                    update(settings.copyWith(mode: mode)),
                              ),
                          ],
                        ),
                        if (onEncodingChanged != null) ...[
                          const SizedBox(height: 16),
                          Text('文本编码（乱码时手动切换）', style: labelStyle),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final enc in TextEncoding.selectable)
                                ChoiceChip(
                                  label: Text(enc.displayName),
                                  selected: TextEncoding.fromLabel(encoding) ==
                                      enc,
                                  onSelected: (_) {
                                    if (enc.label == encoding) return;
                                    setSheetState(() => encoding = enc.label);
                                    onEncodingChanged(enc.label);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ],
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('完成'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

String _modeLabel(ReaderMode mode) => switch (mode) {
      ReaderMode.paged => '左右翻页',
      ReaderMode.scroll => '上下滚动',
    };

String readerFontLabel(ReaderFont font) => switch (font) {
      ReaderFont.system => '系统黑体',
      ReaderFont.serif => '经典宋体',
      ReaderFont.light => '轻盈细黑',
      ReaderFont.kai => '优雅楷体',
    };

String readerLayoutLabel(ReaderLayoutStyle style) => switch (style) {
      ReaderLayoutStyle.cnBook => '中文书版（静读天下）',
      ReaderLayoutStyle.lightNovel => '日轻清朗版',
    };

TextStyle readerFontPreviewStyle(ReaderFont font) =>
    applyReaderFont(const TextStyle(fontSize: 13), font);

/// 把 [ReaderFont] 映射到 Android / 跨平台友好的字体族与回退链。
TextStyle applyReaderFont(TextStyle base, ReaderFont font) => switch (font) {
      ReaderFont.system => base,
      ReaderFont.serif => base.copyWith(
          fontFamily: 'serif',
          fontFamilyFallback: const [
            'Noto Serif CJK SC',
            'Source Han Serif SC',
            'Songti SC',
            'STSong',
            'SimSun',
            'serif',
          ],
        ),
      ReaderFont.light => base.copyWith(
          fontFamily: 'sans-serif-light',
          fontWeight: FontWeight.w300,
        ),
      ReaderFont.kai => base.copyWith(
          fontFamily: 'LXGW WenKai',
          fontFamilyFallback: const [
            'Kaiti SC',
            'STKaiti',
            'KaiTi',
            'FangSong',
            'Noto Serif CJK SC',
            'serif',
          ],
        ),
    };

Widget _stepperRow({
  required String label,
  required String value,
  required TextStyle labelStyle,
  required Color foreground,
  required VoidCallback? onMinus,
  required VoidCallback? onPlus,
}) {
  return Row(
    children: [
      SizedBox(width: 48, child: Text(label, style: labelStyle)),
      IconButton(
        tooltip: '减小$label',
        color: foreground,
        onPressed: onMinus,
        icon: const Icon(Icons.remove),
      ),
      SizedBox(
        width: 48,
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: foreground),
        ),
      ),
      IconButton(
        tooltip: '增大$label',
        color: foreground,
        onPressed: onPlus,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
