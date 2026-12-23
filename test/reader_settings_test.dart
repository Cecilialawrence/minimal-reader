import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_reader/core/reader/reader_settings.dart';
import 'package:minimal_reader/core/reader/text_formatter.dart';
import 'package:minimal_reader/features/reader/cn_book_typesetter.dart';

void main() {
  group('ReaderSettings 序列化', () {
    test('默认值可以往返', () {
      const settings = ReaderSettings();
      expect(ReaderSettings.fromMap(settings.toMap()), settings);
    });

    test('坏数据回落默认值，不抛异常', () {
      final settings = ReaderSettings.fromMap({
        ReaderSettings.keyFontSize: 'abc',
        ReaderSettings.keyLineHeight: '--3',
        ReaderSettings.keyTheme: '不存在的主题',
      });
      expect(settings.fontSize, ReaderSettings.defaultFontSize);
      expect(settings.lineHeight, ReaderSettings.defaultLineHeight);
      expect(settings.theme, ReaderTheme.light);
    });

    test('越界值被夹紧', () {
      final settings = ReaderSettings.fromMap({
        ReaderSettings.keyFontSize: '999',
        ReaderSettings.keyLineHeight: '-3',
      });
      expect(settings.fontSize, ReaderSettings.maxFontSize);
      expect(settings.lineHeight, ReaderSettings.minLineHeight);
    });

    test('空 map 用默认值', () {
      expect(ReaderSettings.fromMap({}), const ReaderSettings());
    });
  });

  group('ReaderSettings 步进', () {
    test('字号在边界内夹紧', () {
      var settings = const ReaderSettings();
      for (var i = 0; i < 20; i++) {
        settings = settings.increasedFont();
      }
      expect(settings.fontSize, ReaderSettings.maxFontSize);
      expect(settings.canIncreaseFont, isFalse);

      for (var i = 0; i < 20; i++) {
        settings = settings.decreasedFont();
      }
      expect(settings.fontSize, ReaderSettings.minFontSize);
      expect(settings.canDecreaseFont, isFalse);
    });

    test('行距累加不产生浮点噪音', () {
      var settings = const ReaderSettings();
      settings = settings.increasedLine();
      expect(settings.lineHeight, 1.8);
      settings = settings.decreasedLine();
      expect(settings.lineHeight, 1.7);
    });

    test('翻页方式可往返，非法值回落左右翻页', () {
      final scroll = const ReaderSettings().copyWith(mode: ReaderMode.scroll);
      expect(ReaderSettings.fromMap(scroll.toMap()).mode, ReaderMode.scroll);
      final bad = ReaderSettings.fromMap({ReaderSettings.keyMode: '不存在'});
      expect(bad.mode, ReaderMode.paged);
    });

    test('切主题不影响排版参数', () {
      final settings = const ReaderSettings().copyWith(theme: ReaderTheme.dark);
      expect(settings.fontSize, ReaderSettings.defaultFontSize);
      expect(settings.lineHeight, ReaderSettings.defaultLineHeight);
    });

    test('字体、排版风格、字距、段距、边距与段首缩进可往返持久化', () {
      final custom = const ReaderSettings()
          .copyWith(
            font: ReaderFont.kai,
            layoutStyle: ReaderLayoutStyle.lightNovel,
            firstLineIndent: false,
          )
          .increasedLetterSpacing()
          .increasedParagraphSpacing()
          .increasedHorizontalMargin();
      final restored = ReaderSettings.fromMap(custom.toMap());
      expect(restored.font, ReaderFont.kai);
      expect(restored.layoutStyle, ReaderLayoutStyle.lightNovel);
      expect(restored.firstLineIndent, isFalse);
      expect(restored.letterSpacing, 0.6);
      expect(restored.paragraphSpacing, 12);
      expect(restored.horizontalMargin, 24);
    });
  });

  group('TextFormatter 段首空两格', () {
    test('正文统一段首空两格并去除多余空行，章节标题与场景分隔符不缩进', () {
      const raw = '第一章 相遇\n  第一段正文。\n\n\u3000\u3000\u3000第二段正文。\n◇ ◇ ◇\n「你好。」';
      final formatted = TextFormatter.formatChapter(
        raw,
        indent: true,
        chapterTitle: '第一章 相遇',
      );
      expect(
        formatted,
        '第一章 相遇\n\u3000\u3000第一段正文。\n\u3000\u3000第二段正文。\n◇ ◇ ◇\n\u3000\u3000「你好。」',
      );
      expect(
        TextFormatter.formatChapter(raw, indent: false),
        '第一章 相遇\n第一段正文。\n第二段正文。\n◇ ◇ ◇\n「你好。」',
      );
    });
  });

  group('CnBookTypesetter 静读天下中文排版引擎', () {
    test('tokenize 保留英文整词与数字不拆散', () {
      final tokens = CnBookTypesetter.tokenize('第1章 Hello2026世界！');
      expect(tokens, ['第', '1', '章', ' ', 'Hello2026', '世', '界', '！']);
    });

    testWidgets('段首 2em 像素缩进在多段间严格一致且末字贴齐右缘', (tester) async {
      const style = TextStyle(fontSize: 18, height: 1.7, letterSpacing: 0.4);
      final layout = CnBookTypesetter.layout(
        text: '这是一段很长的中文测试正文，用来验证首行精确两字缩进以及非末行逐字两端对齐的效果。\n'
            '第二段正文同样应该从完全相同的像素坐标开始缩进，绝对不会因为字距拉伸而歪斜。',
        style: style,
        maxWidth: 320,
        textScaler: TextScaler.noScaling,
        paragraphSpacing: 10,
        firstLineIndent: true,
      );
      expect(layout.lines.length, greaterThanOrEqualTo(4));
      // 第一段首行与第二段首行缩进像素完全一致
      final firstParaLine0 = layout.lines.first;
      expect(firstParaLine0.startX, greaterThan(30));
      final indentedStarts = layout.lines
          .where((l) => l.startX > 0)
          .map((l) => l.startX)
          .toList();
      expect(indentedStarts, hasLength(2));
      expect(indentedStarts[0], closeTo(indentedStarts[1], 0.01));

      // 第一行（非末行）末字右边缘应贴近 maxWidth=320
      final sumW = firstParaLine0.tokenWidths.reduce((a, b) => a + b);
      final rightEdge = firstParaLine0.startX +
          sumW +
          firstParaLine0.gap * (firstParaLine0.tokens.length - 1);
      expect(rightEdge, closeTo(320, 1.0));
    });
  });
}