import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/reader/paginator.dart';
import 'package:minimal_reader/core/reader/reading_position.dart';

void main() {
  // 假 measure：1 个字符 = 1 单位高度。真实 TextPainter 由 UI 侧注入。
  double measure(String s) => s.length.toDouble();

  group('Paginator', () {
    test('切页不丢字、不重叠、覆盖全文', () {
      final text = List.generate(95, (i) => String.fromCharCode(0x4E00 + i)).join();
      final pages = Paginator.layout(text, measure: measure, maxHeight: 10);

      expect(pages.length, 10);
      expect(pages.first.start, 0, reason: '首页必须从头开始');
      expect(pages.last.end, text.length, reason: '末页必须到结尾');
      for (var i = 1; i < pages.length; i++) {
        expect(pages[i].start, pages[i - 1].end, reason: '第 $i 页与上一页之间不能有缝或重叠');
      }

      final joined = pages.map((p) => text.substring(p.start, p.end)).join();
      expect(joined, text, reason: '所有页拼起来必须等于原文');

      for (final p in pages) {
        expect(p.length, lessThanOrEqualTo(10));
      }
    });

    test('可用高度小于一行：每页推进一个字符，不死循环', () {
      final pages = Paginator.layout('一二三四五', measure: measure, maxHeight: 0);
      expect(pages.length, 5);
      expect(pages.every((p) => p.length == 1), isTrue);
      expect(pages.last.end, 5);
    });

    test('空文本返回单页空区间', () {
      final pages = Paginator.layout('', measure: measure, maxHeight: 10);
      expect(pages, const [PageSlot(0, 0)]);
    });

    test('长文本每页实际高度都不超过可用高度', () {
      final text = '第一段。\n' * 500;
      final pages = Paginator.layout(text, measure: measure, maxHeight: 400);
      expect(pages.length, greaterThan(1));
      for (final p in pages) {
        expect(measure(text.substring(p.start, p.end)), lessThanOrEqualTo(400));
      }
    });

    test('页区间互不重叠', () {
      final text = '字' * 237;
      final pages = Paginator.layout(text, measure: measure, maxHeight: 7);
      for (var i = 0; i < pages.length; i++) {
        for (var j = i + 1; j < pages.length; j++) {
          final a = pages[i];
          final b = pages[j];
          final overlap = a.start < b.end && b.start < a.end;
          expect(overlap, isFalse, reason: '页 $i 与页 $j 重叠');
        }
      }
    });

    test('不在 UTF-16 代理对中间切断（emoji）', () {
      const text = '😀😁😂😃😄'; // 每个 emoji 占 2 个 code unit
      final pages = Paginator.layout(text, measure: measure, maxHeight: 3);
      expect(pages.map((p) => text.substring(p.start, p.end)).join(), text);
      for (final p in pages) {
        expect(p.start.isEven, isTrue);
        expect(p.end.isEven, isTrue);
      }
      // 高度不足一行时也不劈开代理对
      final tiny = Paginator.layout(text, measure: measure, maxHeight: 0);
      expect(tiny.length, 5);
      expect(tiny.every((p) => p.length == 2), isTrue);
    });
  });

  group('ReadingPosition.resolveChapterIndex', () {
    const titles = ['序章', '第一章 起风', '第二章 遇敌', '第三章 破局'];

    test('索引与标题一致时直接返回', () {
      expect(ReadingPosition.resolveChapterIndex(titles, 2, '第二章 遇敌'), 2);
    });

    test('分章偏移时按标题找回最近章节', () {
      expect(ReadingPosition.resolveChapterIndex(titles, 0, '第三章 破局'), 3);
      expect(
        ReadingPosition.resolveChapterIndex(['同名', 'x', '同名'], 2, '同名'),
        2,
      );
    });

    test('标题不存在时夹紧回落', () {
      expect(ReadingPosition.resolveChapterIndex(titles, 99, '不存在'), 3);
    });
  });

  group('ReadingPosition.pageOfOffset', () {
    const pages = [PageSlot(0, 10), PageSlot(10, 20), PageSlot(20, 30)];

    test('每个偏移落在正确的页', () {
      expect(ReadingPosition.pageOfOffset(pages, 0), 0);
      expect(ReadingPosition.pageOfOffset(pages, 9), 0);
      expect(ReadingPosition.pageOfOffset(pages, 10), 1);
      expect(ReadingPosition.pageOfOffset(pages, 19), 1);
      expect(ReadingPosition.pageOfOffset(pages, 20), 2);
      expect(ReadingPosition.pageOfOffset(pages, 29), 2);
    });

    test('越界不抛异常', () {
      expect(ReadingPosition.pageOfOffset(pages, -5), 0);
      expect(ReadingPosition.pageOfOffset(pages, 999), 2);
      expect(ReadingPosition.pageOfOffset(const [], 5), 0);
    });
  });

  group('ReadingPosition 锚点', () {
    const chapter = '第一章 风起\n\n他抬起头，看向远方。\n天色已晚，山路难行，他决定先找个地方歇脚。';

    test('抽取的指纹不含空白', () {
      final anchor = ReadingPosition.extractAnchor(chapter, 7, length: 10, minLength: 3);
      expect(anchor, isNotNull);
      expect(anchor!.contains('\n'), isFalse);
      expect(anchor.contains(' '), isFalse);
    });

    test('指纹能在原文里重新定位（忽略空白）', () {
      final anchor = ReadingPosition.extractAnchor(chapter, 7, length: 10, minLength: 3)!;
      final offset = ReadingPosition.resolveOffset(chapter, 0, anchor);
      final rest = chapter.substring(offset).replaceAll(RegExp(r'\s'), '');
      expect(rest.startsWith(anchor), isTrue, reason: '定位结果必须对得上指纹');
    });

    test('偏移处内容对得上指纹时优先用偏移（即使指纹在文中重复出现）', () {
      const repeated = '重复的段落内容，主角继续往前走。重复的段落内容，主角继续往前走。';
      // 取第二段重复处的指纹，但故意把偏移也指向同一处
      final secondStart = repeated.indexOf('重复的段落内容', 10);
      final anchor = ReadingPosition.extractAnchor(repeated, secondStart)!;
      final resolved = ReadingPosition.resolveOffset(repeated, secondStart, anchor);
      expect(resolved, secondStart, reason: '不能因为搜索命中更早的重复段落就跑回去');
    });

    test('指纹失效时回落到原偏移', () {
      expect(ReadingPosition.resolveOffset(chapter, 12, '完全不存在的文本片段'), 12);
    });

    test('越界偏移被夹紧而不是崩溃', () {
      expect(ReadingPosition.resolveOffset(chapter, 99999, null), chapter.length);
      expect(ReadingPosition.resolveOffset(chapter, -7, null), 0);
    });

    test('空章节不崩溃', () {
      expect(ReadingPosition.extractAnchor('', 0), isNull);
      expect(ReadingPosition.resolveOffset('', 5, 'abc'), 0);
    });
  });
}