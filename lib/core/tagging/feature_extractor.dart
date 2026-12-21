import 'dart:math' as math;

import '../data/vocab_loader.dart';
import 'tag_models.dart';

/// 三段正文采样器（开头 / 中段 / 后段），对应实验 0 `make_samples`。
class TextSampler {
  TextSampler._();

  static final RegExp _fragmentTitlePattern = RegExp(
    r'(第\s*[0-9一二三四五六七八九十百千万两]+\s*[章节回]|(?<![a-zA-Z0-9])ch(?:apter)?[\s._-]*\d+(?![a-zA-Z0-9]))',
    caseSensitive: false,
  );

  static TextSamples sample(String text, VocabSampling cfg) {
    final n = text.length;
    if (n == 0) {
      return const TextSamples(head: '', mid: '', tail: '', isShort: true);
    }
    if (n <= cfg.headChars + cfg.midChars + cfg.tailChars) {
      final third = math.max(1, n ~/ 3);
      final headEnd = math.min(n, third);
      final midEnd = math.min(n, third * 2);
      return TextSamples(
        head: text.substring(0, headEnd),
        mid: text.substring(headEnd, midEnd),
        tail: text.substring(midEnd),
        isShort: true,
      );
    }
    final midStart = (n * cfg.midRatio).floor().clamp(0, n);
    final tailStart = (n * cfg.tailRatio).floor().clamp(0, n);
    return TextSamples(
      head: text.substring(0, math.min(n, cfg.headChars)),
      mid: text.substring(midStart, math.min(n, midStart + cfg.midChars)),
      tail: text.substring(tailStart, math.min(n, tailStart + cfg.tailChars)),
      isShort: false,
    );
  }

  /// 判断文件是否疑似单章片段或短篇，用于提示模型按整书主体谨慎判定。
  static bool isLikelyFragment(String title, int textLength) {
    if (textLength > 0 && textLength < 15000) return true;
    return _fragmentTitlePattern.hasMatch(title);
  }
}

/// 特征词提取结果（含实际扫描字数，用于计算每万字密度）。
class FeatureExtractionResult {
  const FeatureExtractionResult({
    required this.stats,
    required this.scannedChars,
  });

  final List<FeatureStat> stats;
  final int scannedChars;
}

/// 结构层强特征词统计（F6 补完，吸收实验 0 R2 改进）：
/// - 使用**每万字密度**而非原始命中次数，消除长短篇体量偏差；
/// - 扣除常见高频修辞/日常停用组合（如「无敌的快感」「眼神交流」），
///   防止普通文被误导成无敌流/扮猪吃虎等结构标签。
class FeatureExtractor {
  FeatureExtractor._();

  /// 默认停用组合：键为特征词，值为需从该词命中数中扣除的日常/修辞短语。
  static const Map<String, List<String>> defaultStopPhrases = {
    '无敌': ['无敌的快感', '爽到无敌', '无敌寂寞', '无敌好', '无敌大'],
    '眼神': ['眼神交流', '眼神一亮', '眼神一凝', '眼神闪烁', '眼神复杂', '眼神躲闪', '收回眼神', '交换眼神'],
    '随手': ['随手关门', '随手拿起', '随手放在', '随手一放', '随手把', '随手将'],
    '看不起': ['看不起病', '看不起书'],
    '普通': ['普通话', '普通人'],
    '回到': ['回到家', '回到房间', '回到座位', '回到学校'],
    '杀': ['杀时间', '杀风景', '杀菌', '杀毒', '杀青'],
    '苟': ['一丝不苟', '不敢苟同'],
    '挑战': ['挑战性'],
    '系统': ['生态系统', '操作系统', '神经网络系统'],
  };

  static FeatureExtractionResult extract(
    String text,
    VocabData vocab, {
    Map<String, List<String>>? extraStopPhrases,
  }) {
    final maxChars = vocab.sampling.featureScanMaxChars;
    final scan = (maxChars > 0 && text.length > maxChars)
        ? text.substring(0, maxChars)
        : text;
    final scannedChars = scan.length;
    if (scannedChars == 0 || vocab.featureWords.isEmpty) {
      return FeatureExtractionResult(stats: const [], scannedChars: scannedChars);
    }

    final stats = <FeatureStat>[];
    for (final entry in vocab.featureWords.entries) {
      var total = 0;
      for (final word in entry.value) {
        if (word.isEmpty) continue;
        var hits = countOccurrences(scan, word);
        if (hits == 0) continue;
        hits -= _stopHits(scan, word, defaultStopPhrases[word]);
        if (extraStopPhrases != null) {
          hits -= _stopHits(scan, word, extraStopPhrases[word]);
        }
        if (hits > 0) total += hits;
      }
      if (total > 0) {
        final rawDensity = (total * 10000.0) / scannedChars;
        final rounded = (rawDensity * 100).round() / 100.0;
        stats.add(FeatureStat(
          tag: entry.key,
          count: total,
          densityPer10k: rounded,
        ));
      }
    }

    stats.sort((a, b) {
      final d = b.densityPer10k.compareTo(a.densityPer10k);
      if (d != 0) return d;
      final c = b.count.compareTo(a.count);
      if (c != 0) return c;
      return a.tag.compareTo(b.tag);
    });
    return FeatureExtractionResult(stats: stats, scannedChars: scannedChars);
  }

  static int _stopHits(String text, String word, List<String>? phrases) {
    if (phrases == null || phrases.isEmpty) return 0;
    var sum = 0;
    for (final phrase in phrases) {
      if (phrase.isEmpty || !phrase.contains(word)) continue;
      sum += countOccurrences(text, phrase) * countOccurrences(phrase, word);
    }
    return sum;
  }

  /// 非重叠子串计数（与 Python `str.count` 语义一致）。
  static int countOccurrences(String text, String pattern) {
    if (pattern.isEmpty || text.length < pattern.length) return 0;
    var count = 0;
    var index = 0;
    while (true) {
      final found = text.indexOf(pattern, index);
      if (found < 0) break;
      count++;
      index = found + pattern.length;
    }
    return count;
  }
}
