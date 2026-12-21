import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/parser/chapter_splitter.dart';

void main() {
  group('ChapterSplitter', () {
    String makeBook(int n) {
      final b = StringBuffer();
      for (var i = 1; i <= n; i++) {
        b.writeln('第${_cn(i)}章 标题$i');
        b.writeln('正文内容' * 60);
        b.writeln();
      }
      return b.toString();
    }

    test('标准章节格式应被正确切分', () {
      final text = makeBook(5);
      final r = ChapterSplitter.split(text);
      expect(r.fallbackUsed, isFalse);
      expect(r.chapters.length, 5);
      expect(r.chapters.first.title, contains('第一章'));
      expect(r.chapters.last.title, contains('第五章'));
      // 区间必须连续且覆盖全文
      expect(r.chapters.first.charStart, 0);
      expect(r.chapters.last.charEnd, text.length);
      for (var i = 0; i < r.chapters.length - 1; i++) {
        expect(r.chapters[i].charEnd, r.chapters[i + 1].charStart);
      }
    });

    test('无章节标题时降级为定长切分而不是失败', () {
      final text = '没有任何章节标记的一段话。' * 2000;
      final r = ChapterSplitter.split(text);
      expect(r.fallbackUsed, isTrue);
      expect(r.chapters, isNotEmpty);
      expect(r.chapters.first.charStart, 0);
      expect(r.chapters.last.charEnd, text.length);
    });

    test('正文中出现“第三章”不构成章节（行首锚定）', () {
      final text = StringBuffer()
        ..writeln('第一章 开始')
        ..writeln('正文内容' * 100)
        ..writeln('他翻开第三章，发现里面写着秘密。')
        ..writeln('正文内容' * 100)
        ..writeln('第二章 结束')
        ..writeln('正文内容' * 100);
      final r = ChapterSplitter.split(text.toString());
      expect(r.fallbackUsed, isFalse);
      expect(r.chapters.length, 2);
    });

    test('空文本不崩溃', () {
      final r = ChapterSplitter.split('');
      expect(r.chapters, isEmpty);
      expect(r.fallbackUsed, isTrue);
    });

    test('孤立短章合并到上一章而不静默丢弃，连续目录行（≥3）则跳过', () {
      final text = StringBuffer()
        ..writeln('第一章 开始')
        ..writeln('目录预览')
        ..writeln('第二章 中间')
        ..writeln('目录预览')
        ..writeln('第三章 结尾')
        ..writeln('目录预览')
        ..writeln('第一章 开始')
        ..writeln('正式第一章内容。' * 50)
        ..writeln('第二章 结尾')
        ..writeln('正式第二章内容。' * 50)
        ..writeln('第三章 短尾声')
        ..writeln('这是一段简短尾声不能被丢弃。');
      final raw = text.toString();
      final r = ChapterSplitter.split(raw);
      expect(r.fallbackUsed, isFalse);
      expect(r.chapters.length, 2);
      final joined =
          r.chapters.map((c) => raw.substring(c.charStart, c.charEnd)).join();
      expect(joined, contains('这是一段简短尾声不能被丢弃'));
      expect(joined, isNot(contains('目录预览')));
    });
  });
}

String _cn(int n) {
  const digits = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
  if (n < 10) return digits[n];
  if (n < 20) return '十${n % 10 == 0 ? '' : digits[n % 10]}';
  return '${digits[n ~/ 10]}十${n % 10 == 0 ? '' : digits[n % 10]}';
}