import 'dart:convert';
import 'dart:typed_data';

import 'package:enough_convert/big5.dart';
import 'package:enough_convert/gbk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/parser/encoding_detector.dart';

void main() {
  group('EncodingDetector', () {
    test('UTF-8 中文应识别为 utf-8 且无损', () {
      const text = '第一章 夜驭行尸斩妖魔\n大乾边陲，益州。已是三更时分，城中逐渐安静下来。';
      final bytes = Uint8List.fromList(utf8.encode(text));
      final r = EncodingDetector.detect(bytes);
      expect(r.encoding, TextEncoding.utf8);
      expect(r.uncertain, isFalse);
      expect(r.text, text);
    });

    test('UTF-8 BOM 必须剥离，否则首字符变脏', () {
      const text = '第一章 测试';
      final bytes =
          Uint8List.fromList(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(text)]);
      final r = EncodingDetector.detect(bytes);
      expect(r.encoding, TextEncoding.utf8Bom);
      expect(r.bomStripped, isTrue);
      expect(r.bomLength, 3);
      expect(r.text, text);
      expect(r.text.startsWith('\uFEFF'), isFalse);
    });

    test('GBK 文件应识别为 gb18030 并正确解码', () {
      const text = '第一章 夜驭行尸斩妖魔\n大乾边陲，益州。已是三更时分，城中逐渐安静下来。';
      final bytes = Uint8List.fromList(gbk.encode(text));
      final r = EncodingDetector.detect(bytes);
      expect(r.encoding, TextEncoding.gb18030);
      expect(r.uncertain, isFalse);
      expect(r.text, contains('斩妖魔'));
    });

    test('GBK 文件夹杂单个损坏字节时不应退回 UTF-8 导致全书乱码', () {
      final text = '第一章 这是正常的简体中文正文内容，主角一路修炼突破境界。' * 40;
      final encoded = gbk.encode(text);
      // 在末尾插入一个非法字节（0xFF 不是有效 GBK 首字节）
      final corrupted = Uint8List.fromList([...encoded, 0xFF]);
      final r = EncodingDetector.detect(corrupted);
      expect(r.encoding, TextEncoding.gb18030);
      expect(r.text, contains('主角一路修炼突破境界'));
      expect(r.text, contains('\uFFFD'));
    });

    test('BIG5 繁体中文应识别为 big5 并正确解码', () {
      const text = '第一章 這是繁體中文小說的正文內容，他在這個世界裡不斷修煉，'
          '為了讓自己的力量變得更強，經歷了許多困難與考驗，卻從未放棄過希望。';
      final bytes = Uint8List.fromList(big5.encode(text));
      final r = EncodingDetector.detect(bytes);
      expect(r.encoding, TextEncoding.big5);
      expect(r.uncertain, isFalse);
      expect(r.text, text);
    });

    test('短文件末尾含非法 UTF-8 字节不应被误判为合法 UTF-8', () {
      // 未截断的短文件，末尾带半个 UTF-8 序列 0xE4
      final bytes = Uint8List.fromList([...utf8.encode('hello'), 0xE4]);
      final r = EncodingDetector.detect(bytes);
      expect(r.encoding, isNot(TextEncoding.utf8));
    });

    test('UTF-16LE BOM 正确解码且计算 commonRatio', () {
      const text = '第一章 这是测试中文内容，他在世界里行走。';
      final bytes = BytesBuilder()..add(const <int>[0xFF, 0xFE]);
      for (final u in text.codeUnits) {
        bytes.add(<int>[u & 0xFF, (u >> 8) & 0xFF]);
      }
      final raw = bytes.toBytes();
      final r = EncodingDetector.detect(raw);
      expect(r.encoding, TextEncoding.utf16le);
      expect(r.bomLength, 2);
      expect(r.text, text);
      expect(r.commonRatio, greaterThan(0.5));

      // 强制指定 utf-16le 时也必须剥离 BOM
      final forced = EncodingDetector.detect(raw, forceEncoding: 'utf-16le');
      expect(forced.text, text);
      expect(forced.text.startsWith('\uFEFF'), isFalse);
      expect(forced.bomLength, 2);
    });

    test('UTF-16BE BOM 强制解码也必须剥离 BOM', () {
      const text = '第一章 测试';
      final bytes = BytesBuilder()..add(const <int>[0xFE, 0xFF]);
      for (final u in text.codeUnits) {
        bytes.add(<int>[(u >> 8) & 0xFF, u & 0xFF]);
      }
      final forced =
          EncodingDetector.detect(bytes.toBytes(), forceEncoding: 'utf-16be');
      expect(forced.text, text);
      expect(forced.bomLength, 2);
    });

    test('空文件返回 uncertain', () {
      final r = EncodingDetector.detect(Uint8List(0));
      expect(r.text, isEmpty);
      expect(r.uncertain, isTrue);
    });

    test('强制指定编码跳过检测（含 big5 与 gb18030）', () {
      const text = '第一章 測試中文';
      final bytes = Uint8List.fromList(big5.encode(text));
      final r = EncodingDetector.detect(bytes, forceEncoding: 'big5');
      expect(r.encoding, TextEncoding.big5);
      expect(r.text, text);
      expect(r.note, contains('用户指定'));
    });

    test('字符偏移转字节偏移（中英混排 + 代理对）', () {
      const text = 'ab中😀d';
      final map = EncodingDetector.charToByteOffsets(text, [0, 2, 3, 5, 6]);
      expect(map[0], 0);
      expect(map[2], 2);
      expect(map[3], 5);
      expect(map[5], 9);
      expect(map[6], 10);
    });
  });
}
