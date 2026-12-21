// 纯 Dart 验证工具：不需要 Flutter，装好 Dart 即可跑。
// 用途：拿真实书库验证「编码检测 + 分章」是否正确。
//
// 用法：
//   dart run tool/verify_core.dart [目录]
//   默认目录：scripts/experiment0/books

import 'dart:io';

import 'package:minimal_reader/core/parser/chapter_splitter.dart';
import 'package:minimal_reader/core/parser/encoding_detector.dart';
import 'package:minimal_reader/core/utils/text_cleaner.dart';

Future<void> main(List<String> args) async {
  final dirPath = args.isNotEmpty ? args[0] : 'scripts/experiment0/books';
  final dir = Directory(dirPath);
  if (!dir.existsSync()) {
    stderr.writeln('目录不存在：$dirPath');
    exit(1);
  }

  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.txt'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  if (files.isEmpty) {
    stderr.writeln('目录里没有 .txt 文件：$dirPath');
    exit(1);
  }

  stdout.writeln('共 ${files.length} 个文件，开始验证\n');
  stdout.writeln('${_pad('文件', 34)} ${_pad('编码', 11)} ${_pad('章节', 7)}'
      ' ${_pad('降级', 5)} ${_pad('常用字', 7)} ${_pad('耗时', 7)} 备注');
  stdout.writeln('-' * 100);

  final encodingCount = <String, int>{};
  var fallbackCount = 0;
  var uncertainCount = 0;
  var totalMs = 0;

  for (final f in files) {
    final sw = Stopwatch()..start();
    final bytes = await f.readAsBytes();
    final result = EncodingDetector.detect(bytes);
    final split = ChapterSplitter.split(TextCleaner.clean(result.text));
    sw.stop();
    totalMs += sw.elapsedMilliseconds;

    encodingCount[result.encoding.label] =
        (encodingCount[result.encoding.label] ?? 0) + 1;
    if (split.fallbackUsed) fallbackCount++;
    if (result.uncertain) uncertainCount++;

    final name = _baseName(f.path);
    stdout.writeln('${_pad(name, 34)} ${_pad(result.encoding.label, 11)}'
        ' ${_pad('${split.chapters.length}', 7)}'
        ' ${_pad(split.fallbackUsed ? '是' : '否', 5)}'
        ' ${_pad(result.commonRatio.toStringAsFixed(2), 7)}'
        ' ${_pad('${sw.elapsedMilliseconds}ms', 7)}'
        ' ${result.uncertain ? '[不确定] ' : ''}${split.note}');
  }

  stdout.writeln('-' * 100);
  stdout.writeln('\n编码分布：$encodingCount');
  stdout.writeln('降级为定长切分：$fallbackCount / ${files.length}');
  stdout.writeln('编码不确定：$uncertainCount / ${files.length}');
  stdout.writeln('总耗时：${totalMs}ms（平均 ${(totalMs / files.length).toStringAsFixed(0)}ms/本）');

  // 硬指标：任何一本编码不确定都应被人工检查
  if (uncertainCount > 0) {
    stdout.writeln('\n⚠️ 有 $uncertainCount 本书编码不确定，UI 必须提供手动切换编码入口。');
  } else {
    stdout.writeln('\n✅ 全部文件编码判定通过。');
  }
}

String _baseName(String path) {
  final i = path.lastIndexOf(Platform.pathSeparator);
  return i < 0 ? path : path.substring(i + 1);
}

String _pad(String s, int width) {
  // 中文占 2 列，粗略按字符宽度补齐
  var w = 0;
  for (final r in s.runes) {
    w += r > 0x2E80 ? 2 : 1;
  }
  return s + ' ' * (width - w).clamp(0, width);
}