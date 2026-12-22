import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/utils/text_cleaner.dart';

void main() {
  group('TextCleaner', () {
    test('清除下载站水印与网址行', () {
      const raw = '''
Download From: www.soushu2035.com
本文件来自尚香书苑，仅供交流学习使用。
第一章 开始
大乾边陲，益州。
''';
      final cleaned = TextCleaner.clean(raw);
      expect(cleaned.contains('soushu'), isFalse);
      expect(cleaned.contains('尚香'), isFalse);
      expect(cleaned.contains('大乾边陲'), isTrue);
    });

    test('保留正常正文段落（不误杀「孙尚香」等正常人名，且去除 CRLF）', () {
      const raw = '第一段正文。\r\n孙尚香笑道：「今日天气甚好。」  \r\n';
      final cleaned = TextCleaner.clean(raw);
      expect(cleaned, contains('第一段正文'));
      expect(cleaned, contains('孙尚香笑道'));
      expect(cleaned, isNot(contains('\r')));
    });

    test('保留日轻假名台词与场景分隔符', () {
      const raw = '「……うそ、でしょ……？」\n◇　◇　◇\n——————\n「真的吗？」\n';
      final cleaned = TextCleaner.clean(raw);
      expect(cleaned, contains('「……うそ、でしょ……？」'));
      expect(cleaned, contains('◇　◇　◇'));
      expect(cleaned, contains('——————'));
    });

    test('三段采样：短文本只取开头', () {
      final r = TextCleaner.sample('短文本' * 10);
      expect(r.head, isNotEmpty);
      expect(r.mid, isEmpty);
      expect(r.tail, isEmpty);
    });

    test('三段采样：长文本取首/30%/70%', () {
      final text = List.generate(3000, (i) => '字$i').join();
      final r = TextCleaner.sample(text, headChars: 100, midChars: 50, tailChars: 50);
      expect(r.head.length, 100);
      expect(r.mid.length, 50);
      expect(r.tail.length, 50);
    });
  });
}